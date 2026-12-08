import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/db/app_database.dart';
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
import '../../nutrition/domain/nutrition_goal_entity.dart';
import '../../nutrition/domain/nutrition_repo.dart';
import '../../saved_foods/data/saved_food_repo_impl.dart';
import '../../saved_foods/domain/saved_food_entity.dart';
import '../../saved_foods/domain/saved_food_repo.dart';
import '../../sessions/data/session_repo_impl.dart';
import '../../sessions/domain/session_entity.dart';
import '../../sessions/domain/session_repo.dart';
import '../../sessions/domain/session_usecases.dart';
import '../../sessions/domain/set_log_entity.dart';
import '../../settings/data/settings_repo_impl.dart';
import '../../settings/domain/settings_repo.dart';
import '../../workouts/data/workout_repo_impl.dart';
import '../../workouts/domain/workout_entity.dart';
import '../../workouts/domain/workout_exercise_entity.dart';
import '../../workouts/domain/workout_repo.dart';
import '../domain/proposal_entity.dart';
import '../domain/proposal_payloads.dart';
import '../domain/proposal_repo.dart';

/// Routes approved payloads to the feature repositories, in one transaction.
final class ProposalCommitterImpl implements ProposalCommitter {
  ProposalCommitterImpl({
    required this._db,
    required this.saved,
    required this.exercises,
    required this.workouts,
    required this.sessions,
    required this.body,
    required this.nutrition,
    required this.settings,
  });

  final AppDatabase _db;
  final SavedFoodRepo saved;
  final ExerciseRepo exercises;
  final WorkoutRepo workouts;
  final SessionRepo sessions;
  final BodyRepo body;
  final NutritionRepo nutrition;
  final SettingsRepo settings;

  @override
  Future<String> commit(ProposalKind kind, Map<String, dynamic> p, {String source = 'claude', String? sourceFile}) =>
      _db.transaction(() async {
        switch (kind) {
          case ProposalKind.mealLog:
            return _meal(p, source);
          case ProposalKind.exercises:
            var n = 0;
            for (final e in ProposalPayloads.included(p['exercises'])) {
              if (await exercises.byName(e['name'] as String) == null) {
                await _exercise(e, source);
                n++;
              }
            }
            return 'Added $n exercise${n == 1 ? '' : 's'}';
          case ProposalKind.workout:
            await workouts.save(await _workoutFrom(p, source));
            return 'Saved workout ${p['name']}';
          case ProposalKind.sessionLog:
            return _sessions(p, source);
          case ProposalKind.bodyEntry:
            final entries = ProposalPayloads.included(p['entries']);
            for (final e in entries) {
              await body.upsert(
                BodyEntry(
                  day: Days.parse(e['date'] as String),
                  weight: (e['weight_kg'] as num?)?.toDouble(),
                  waist: (e['waist_cm'] as num?)?.toDouble(),
                  chest: (e['chest_cm'] as num?)?.toDouble(),
                  arm: (e['arm_cm'] as num?)?.toDouble(),
                  hips: (e['hips_cm'] as num?)?.toDouble(),
                  note: e['note'] as String? ?? '',
                  source: source,
                ),
              );
            }
            return 'Saved ${entries.length} body entr${entries.length == 1 ? 'y' : 'ies'}';
          case ProposalKind.intakeTargets:
            await nutrition.saveGoal(
              NutritionGoal(
                kcal: (p['kcal'] as num).toDouble(),
                protein: (p['protein_g'] as num).toDouble(),
                carbs: (p['carbs_g'] as num?)?.toDouble(),
              ),
            );
            return 'Targets updated';
        }
      });

  // ------------------------------------------------------------ nutrition

  /// Every dish becomes its own entry. Nothing else is created; a dish goes to the saved list only when the user
  /// switched "Save for later" on while reviewing.
  Future<String> _meal(Map<String, dynamic> p, String source) async {
    final meal = Meal.values.byName(p['meal'] as String);
    final day = Days.parse(p['day'] as String);
    final time = p['time'] as String?;
    final at = time == null
        ? (day.isToday ? DateTime.now() : day.add(Duration(minutes: meal.defaultMinutes)))
        : day.add(Duration(hours: int.parse(time.substring(0, 2)), minutes: int.parse(time.substring(3, 5))));
    final dishes = ProposalPayloads.included(p['dishes']);
    final entries = <FoodLogEntry>[];
    var kept = 0;
    for (final d in dishes) {
      final grams = (d['grams'] as num?)?.toDouble();
      final macros = Macros(
        kcal: (d['kcal'] as num).toDouble(),
        protein: (d['protein_g'] as num).toDouble(),
        carbs: (d['carbs_g'] as num).toDouble(),
        fat: (d['fat_g'] as num).toDouble(),
      );
      final note = d['ingredients'] as String? ?? '';
      entries.add(
        FoodLogEntry(
          day: day,
          loggedAt: at,
          meal: meal,
          name: d['name'] as String,
          grams: grams,
          macros: macros,
          source: source == 'import' ? LogSource.import : LogSource.claude,
          note: note,
        ),
      );
      if (d['save'] == true) {
        await saved.save(
          SavedFood(
            name: d['name'] as String,
            grams: grams,
            macros: macros,
            note: note,
            source: source == 'import' ? SavedFoodSource.import : SavedFoodSource.claude,
          ),
        );
        kept++;
      }
    }
    await nutrition.addAll(entries);
    final n = entries.length;
    return 'Logged $n dish${n == 1 ? '' : 'es'} to ${meal.label.toLowerCase()}${kept == 0 ? '' : ', saved $kept for later'}';
  }

  // ------------------------------------------------------------ training

  Future<Exercise> _exercise(Map<String, dynamic> e, String source) async {
    final id = e['exercise_id'] as int?;
    if (id != null) {
      final ex = await exercises.byId(id);
      if (ex != null) return ex;
    }
    final byName = await exercises.byName(e['name'] as String);
    if (byName != null) return byName;
    final ex = Exercise.fromJson(e, source: source);
    return ex.copyWith(id: await exercises.save(ex));
  }

  Future<Workout> _workoutFrom(Map<String, dynamic> p, String source) async => Workout(
    name: p['name'] as String,
    notes: p['notes'] as String? ?? '',
    source: source,
    exercises: [
      for (final e in (p['exercises'] as List).cast<Map<String, dynamic>>())
        WorkoutExercise(
          exercise: await _exercise(e, source),
          targetSets: e['sets'] as int? ?? 3,
          targetReps: e['reps'] as int?,
          targetWeight: (e['weight_kg'] as num?)?.toDouble(),
          targetDurationSec: e['duration_sec'] as int?,
          targetDistance: (e['distance'] as num?)?.toDouble(),
        ),
    ],
  );

  Future<String> _sessions(Map<String, dynamic> p, String source) async {
    final profile = await settings.getProfile();
    final weight = (await body.latestWeight())?.weight;
    final bmr = profile == null ? 1700.0 : EnergyCalculator.bmrFor(profile, weightKg: weight);
    final save = SaveCompletedSessionUseCase(sessions, const EstimateSessionKcalUseCase());
    final list = ProposalPayloads.included(p['sessions']);
    for (final s in list) {
      final start = DateTime.parse(s['started_at'] as String);
      final sets = <SetLog>[];
      var order = 0;
      for (final e in (s['exercises'] as List).cast<Map<String, dynamic>>()) {
        final ex = await _exercise(e, source);
        var idx = 0;
        for (final set in (e['sets'] as List).cast<Map<String, dynamic>>()) {
          sets.add(
            SetLog(
              exerciseId: ex.id!,
              exerciseName: ex.name,
              trackingType: ex.trackingType,
              exerciseOrder: order,
              setIndex: idx++,
              weight: (set['weight_kg'] as num?)?.toDouble(),
              reps: set['reps'] as int?,
              durationSec: set['duration_sec'] as int?,
              distance: (set['distance'] as num?)?.toDouble(),
              loggedAt: start,
            ),
          );
        }
        order++;
      }
      await save(
        Session(
          name: s['name'] as String,
          startedAt: start,
          endedAt: start,
          kcalBurned: (s['kcal_burned'] as num?)?.toDouble(),
          kcalManual: s['kcal_burned'] != null,
          notes: s['notes'] as String? ?? '',
          sets: sets,
          source: source,
        ),
        bmr: bmr,
      );
    }
    return 'Saved ${list.length} workout${list.length == 1 ? '' : 's'}';
  }
}

final proposalCommitterProvider = Provider<ProposalCommitter>(
  (ref) => ProposalCommitterImpl(
    db: ref.watch(appDatabaseProvider),
    saved: ref.watch(savedFoodRepoProvider),
    exercises: ref.watch(exerciseRepoProvider),
    workouts: ref.watch(workoutRepoProvider),
    sessions: ref.watch(sessionRepoProvider),
    body: ref.watch(bodyRepoProvider),
    nutrition: ref.watch(nutritionRepoProvider),
    settings: ref.watch(settingsRepoProvider),
  ),
);
