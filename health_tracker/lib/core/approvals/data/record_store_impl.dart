import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../utils/exceptions/app_exception.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../body/data/body_repo_impl.dart';
import '../../body/domain/body_entry_entity.dart';
import '../../body/domain/body_repo.dart';
import '../../exercises/data/exercise_repo_impl.dart';
import '../../exercises/domain/exercise_entity.dart';
import '../../exercises/domain/exercise_repo.dart';
import '../../nutrition/data/nutrition_repo_impl.dart';
import '../../nutrition/domain/energy_calculator.dart';
import '../../nutrition/domain/food_log_entry_entity.dart';
import '../../nutrition/domain/nutrition_repo.dart';
import '../../sessions/data/session_repo_impl.dart';
import '../../sessions/domain/session_entity.dart';
import '../../sessions/domain/session_repo.dart';
import '../../sessions/domain/session_usecases.dart';
import '../../settings/data/settings_repo_impl.dart';
import '../../settings/domain/settings_repo.dart';
import '../../workouts/data/workout_repo_impl.dart';
import '../../workouts/domain/workout_repo.dart';
import '../domain/record_store.dart';
import '../domain/record_type.dart';
import 'proposed_exercises.dart';

/// Routes edits and deletions of existing records to the feature repositories.
final class RecordStoreImpl implements RecordStore {
  RecordStoreImpl({
    required this.exercises,
    required this.workouts,
    required this.sessions,
    required this.body,
    required this.nutrition,
    required this.settings,
  });

  final ExerciseRepo exercises;
  final WorkoutRepo workouts;
  final SessionRepo sessions;
  final BodyRepo body;
  final NutritionRepo nutrition;
  final SettingsRepo settings;

  static const _source = 'ai';

  @override
  Future<Map<String, dynamic>?> snapshot(RecordType type, int id, {bool forDelete = false}) async {
    switch (type) {
      case RecordType.foodEntry:
        return (await nutrition.byId(id))?.toJson();
      case RecordType.activity:
        return (await nutrition.activityById(id))?.toJson();
      case RecordType.workout:
        return (await workouts.byId(id))?.toJson();
      case RecordType.bodyEntry:
        return (await body.byId(id))?.toJson();
      case RecordType.session:
        final s = await sessions.byId(id);
        // The running workout belongs to the logger.
        return s == null || s.isRunning ? null : s.toJson();
      case RecordType.exercise:
        final e = await exercises.byId(id);
        if (e == null || !forDelete) return e?.toJson();
        final sets = await sessions.setsForExercise(id);
        final used = (await workouts.getAll()).where((w) => w.exercises.any((x) => x.exercise.id == id));
        return {
          ...e.toJson(),
          'logged_sets': sets.length,
          'logged_in': {for (final s in sets) s.sessionId}.length,
          'used_in': used.length,
        };
    }
  }

  @override
  Future<void> check(RecordType type, int id, Map<String, dynamic> set) async {
    if (type == RecordType.exercise && set['name'] != null) {
      final other = await exercises.byName(set['name'] as String);
      if (other != null && other.id != id) {
        throw ValidationException(
          'There already is an exercise called "${other.name}".',
          code: ErrorCode.exerciseExists,
          args: [other.name],
        );
      }
    }
    if (type == RecordType.bodyEntry) {
      final now = (await body.byId(id))?.toJson() ?? const {};
      final after = {...now, ...set};
      if (['weight_kg', 'waist_cm', 'chest_cm', 'arm_cm', 'hips_cm'].every((k) => after[k] == null)) {
        throw const ValidationException(
          'No value would be left. Delete the entry instead.',
          code: ErrorCode.noValueLeft,
        );
      }
    }
  }

  @override
  Future<void> apply(RecordType type, int id, Map<String, dynamic> set) async {
    await check(type, id, set);
    switch (type) {
      case RecordType.foodEntry:
        await nutrition.update(_food((await nutrition.byId(id))!, set));
      case RecordType.activity:
        final a = (await nutrition.activityById(id))!;
        await nutrition.updateActivity(
          ActivityEntry(
            id: id,
            day: set['day'] == null ? a.day : Days.parse(set['day'] as String),
            name: set['name'] as String? ?? a.name,
            kcal: _d(set, 'kcal', a.kcal)!,
          ),
        );
      case RecordType.exercise:
        final e = (await exercises.byId(id))!;
        await exercises.save(
          e.copyWith(
            name: set['name'] as String?,
            muscleGroups: (set['muscle_groups'] as List?)?.cast<String>(),
            equipment: set['equipment'] as String?,
            category: ExerciseCategory.values.asNameMap()[set['category']],
            notes: set['notes'] as String?,
          ),
        );
      case RecordType.workout:
        final w = (await workouts.byId(id))!;
        await workouts.save(
          w.copyWith(
            name: set['name'] as String?,
            notes: set['notes'] as String?,
            exercises: set['exercises'] == null
                ? null
                : await ProposedExercises(exercises).forWorkout(set['exercises'], _source),
          ),
        );
      case RecordType.session:
        await _session((await sessions.byId(id))!, set);
      case RecordType.bodyEntry:
        final b = (await body.byId(id))!;
        await body.update(
          BodyEntry(
            id: id,
            day: b.day,
            weight: _d(set, 'weight_kg', b.weight),
            waist: _d(set, 'waist_cm', b.waist),
            chest: _d(set, 'chest_cm', b.chest),
            arm: _d(set, 'arm_cm', b.arm),
            hips: _d(set, 'hips_cm', b.hips),
            note: set['note'] as String? ?? b.note,
            source: b.source,
          ),
        );
    }
  }

  @override
  Future<void> delete(RecordType type, int id) => switch (type) {
    RecordType.foodEntry => nutrition.delete(id),
    RecordType.activity => nutrition.deleteActivity(id),
    RecordType.exercise => exercises.delete(id),
    RecordType.workout => workouts.delete(id),
    RecordType.session => sessions.delete(id),
    RecordType.bodyEntry => body.delete(id),
  };

  /// The new value when the field is being changed (null clears it), else the current one.
  static double? _d(Map<String, dynamic> set, String key, double? now) =>
      set.containsKey(key) ? (set[key] as num?)?.toDouble() : now;

  static FoodLogEntry _food(FoodLogEntry e, Map<String, dynamic> set) {
    final day = set['day'] == null ? e.day : Days.parse(set['day'] as String);
    final time = (set['time'] as String? ?? e.loggedAt.hhmm).split(':').map(int.parse).toList();
    return FoodLogEntry(
      id: e.id,
      day: day,
      loggedAt: DateTime(day.year, day.month, day.day, time[0], time[1]),
      meal: Meal.values.asNameMap()[set['meal']] ?? e.meal,
      name: set['name'] as String? ?? e.name,
      grams: _d(set, 'grams', e.grams),
      // Servings (old entries only) no longer fit once the amount is given in grams.
      servings: set.containsKey('grams') ? null : e.servings,
      macros: Macros(
        kcal: _d(set, 'kcal', e.macros.kcal)!,
        protein: _d(set, 'protein_g', e.macros.protein)!,
        carbs: _d(set, 'carbs_g', e.macros.carbs)!,
        fat: _d(set, 'fat_g', e.macros.fat)!,
      ),
      source: e.source,
      note: set['note'] as String? ?? e.note,
      groupTitle: e.groupTitle,
    );
  }

  Future<void> _session(Session s, Map<String, dynamic> set) async {
    final start = set['started_at'] == null ? s.startedAt : DateTime.parse(set['started_at'] as String);
    final sets = set['exercises'] == null
        ? s.sets
        : await ProposedExercises(exercises).forSession(set['exercises'], _source, start);
    var next = s.copyWith(
      name: set['name'] as String?,
      notes: set['notes'] as String?,
      startedAt: start,
      endedAt: s.endedAt?.add(start.difference(s.startedAt)),
      sets: sets,
    );
    if (set['kcal_burned'] != null) {
      next = next.copyWith(kcalBurned: (set['kcal_burned'] as num).toDouble(), kcalManual: true);
    } else if (set.containsKey('kcal_burned') || (set['exercises'] != null && !s.kcalManual)) {
      final kcal = const EstimateSessionKcalUseCase()(next, bmr: await currentBmr(settings, body));
      next = next.copyWith(kcalBurned: kcal.roundToDouble(), kcalManual: false);
    }
    await sessions.update(next);
    if (set['exercises'] != null) {
      for (final x in s.sets) {
        await sessions.deleteSet(x.id!);
      }
      for (final x in sets) {
        await sessions.addSet(s.id!, x);
      }
    }
    if (set['exercises'] != null || set['started_at'] != null) {
      for (final id in {...s.sets.map((x) => x.exerciseId), ...sets.map((x) => x.exerciseId)}) {
        await _recomputeRecords(id);
      }
    }
  }

  /// Personal records depend on the order and values of all sets (F-PR-02); the first set is a baseline.
  Future<void> _recomputeRecords(int exerciseId) async {
    double? best;
    for (final d in await sessions.setsForExercise(exerciseId)) {
      final pr = best != null && d.set.score > best;
      if (best == null || d.set.score > best) best = d.set.score;
      if (pr != d.set.isPr) await sessions.updateSet(d.set.copyWith(isPr: pr));
    }
  }
}

/// BMR for burn estimates; an average one before onboarding.
Future<double> currentBmr(SettingsRepo settings, BodyRepo body) async {
  final profile = await settings.getProfile();
  final weight = (await body.latestWeight())?.weight;
  return profile == null ? 1700.0 : EnergyCalculator.bmrFor(profile, weightKg: weight);
}

final recordStoreProvider = Provider<RecordStore>(
  (ref) => RecordStoreImpl(
    exercises: ref.watch(exerciseRepoProvider),
    workouts: ref.watch(workoutRepoProvider),
    sessions: ref.watch(sessionRepoProvider),
    body: ref.watch(bodyRepoProvider),
    nutrition: ref.watch(nutritionRepoProvider),
    settings: ref.watch(settingsRepoProvider),
  ),
);
