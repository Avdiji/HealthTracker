import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/proposal_text.dart';
import '../../../services/db/app_database.dart';
import '../../../utils/exceptions/app_exception.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../body/data/body_repo_impl.dart';
import '../../body/domain/body_entry_entity.dart';
import '../../body/domain/body_repo.dart';
import '../../exercises/data/exercise_repo_impl.dart';
import '../../exercises/domain/exercise_repo.dart';
import '../../nutrition/data/nutrition_repo_impl.dart';
import '../../nutrition/domain/food_log_entry_entity.dart';
import '../../nutrition/domain/nutrition_goal_entity.dart';
import '../../nutrition/domain/nutrition_repo.dart';
import '../../saved_foods/data/saved_food_repo_impl.dart';
import '../../saved_foods/domain/saved_food_entity.dart';
import '../../saved_foods/domain/saved_food_repo.dart';
import '../../schedule/data/schedule_repo_impl.dart';
import '../../schedule/domain/schedule_repo.dart';
import '../../sessions/data/session_repo_impl.dart';
import '../../sessions/domain/session_entity.dart';
import '../../sessions/domain/session_repo.dart';
import '../../sessions/domain/session_usecases.dart';
import '../../settings/data/settings_repo_impl.dart';
import '../../settings/domain/settings_repo.dart';
import '../../workouts/data/workout_repo_impl.dart';
import '../../workouts/domain/workout_entity.dart';
import '../../workouts/domain/workout_repo.dart';
import '../domain/commit_result.dart';
import '../domain/plan_proposal_usecases.dart';
import '../domain/proposal_entity.dart';
import '../domain/proposal_payloads.dart';
import '../domain/proposal_repo.dart';
import '../domain/record_store.dart';
import '../domain/record_type.dart';
import 'proposed_exercises.dart';
import 'record_store_impl.dart';

/// Routes approved payloads to the feature repositories, in one transaction.
final class ProposalCommitterImpl implements ProposalCommitter {
  ProposalCommitterImpl({
    required this._db,
    required this.saved,
    required this.exercises,
    required this.workouts,
    required this.schedule,
    required this.sessions,
    required this.body,
    required this.nutrition,
    required this.settings,
    required this.records,
  });

  final AppDatabase _db;
  final SavedFoodRepo saved;
  final ExerciseRepo exercises;
  final WorkoutRepo workouts;
  final ScheduleRepo schedule;
  final SessionRepo sessions;
  final BodyRepo body;
  final NutritionRepo nutrition;
  final SettingsRepo settings;
  final RecordStore records;

  ProposedExercises get _proposed => ProposedExercises(exercises);

  @override
  Future<CommitResult> commit(ProposalKind kind, Map<String, dynamic> p, {String source = 'ai', String? sourceFile}) =>
      _db.transaction(() async {
        switch (kind) {
          case ProposalKind.mealLog:
            return _meal(p, source);
          case ProposalKind.exercises:
            var n = 0;
            for (final e in ProposalPayloads.included(p['exercises'])) {
              if (await exercises.byName(e['name'] as String) == null) {
                await _proposed.resolve(e, source);
                n++;
              }
            }
            return CommitResult(kind, count: n);
          case ProposalKind.workout:
            await workouts.save(await _workoutFrom(p, source));
            return CommitResult(kind, name: p['name'] as String);
          case ProposalKind.workoutPlan:
            return CommitResult(kind, count: await ApplyPlanProposalUseCase(schedule, workouts)(p, label: planLabel));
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
            return CommitResult(kind, count: entries.length);
          case ProposalKind.intakeTargets:
            await nutrition.saveGoal(
              NutritionGoal(
                kcal: (p['kcal'] as num).toDouble(),
                protein: (p['protein_g'] as num).toDouble(),
                carbs: (p['carbs_g'] as num?)?.toDouble(),
              ),
            );
            return CommitResult(kind);
          case ProposalKind.edit:
          case ProposalKind.delete:
            return _change(p, isDelete: kind == ProposalKind.delete);
        }
      });

  // ------------------------------------------------------------ nutrition

  /// Every dish becomes its own entry. Nothing else is created; a dish goes to the saved list only when the user
  /// switched "Save for later" on while reviewing.
  Future<CommitResult> _meal(Map<String, dynamic> p, String source) async {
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
          source: source == 'import' ? LogSource.import : LogSource.ai,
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
            source: source == 'import' ? SavedFoodSource.import : SavedFoodSource.ai,
          ),
        );
        kept++;
      }
    }
    await nutrition.addAll(entries);
    return CommitResult(ProposalKind.mealLog, count: entries.length, meal: meal, savedForLater: kept);
  }

  // ------------------------------------------------------------ edits & deletions

  /// Everything is checked before anything is touched: a record that changed since the proposal stops the approval.
  Future<CommitResult> _change(Map<String, dynamic> p, {required bool isDelete}) async {
    final items = ProposalPayloads.included(p['items']);
    if (items.isEmpty) {
      throw const ValidationException('Nothing selected.', code: ErrorCode.nothingSelected);
    }
    for (final i in items) {
      final now = await records.snapshot(RecordType.byId(i['type'])!, i['id'] as int, forDelete: isDelete);
      if (now == null) {
        throw NotFoundException('${i['label']} no longer exists.', code: ErrorCode.recordGone, args: [recordLabel(i)]);
      }
      if (jsonEncode(now) != jsonEncode(i['before'])) {
        throw ValidationException(
          '${i['label']} has changed since this was proposed.',
          code: ErrorCode.recordChanged,
          args: [recordLabel(i)],
        );
      }
    }
    for (final i in items) {
      final type = RecordType.byId(i['type'])!, id = i['id'] as int;
      isDelete ? await records.delete(type, id) : await records.apply(type, id, i['set'] as Map<String, dynamic>);
    }
    return CommitResult(
      isDelete ? ProposalKind.delete : ProposalKind.edit,
      count: items.length,
      record: items.length == 1 ? items.single : null,
    );
  }

  // ------------------------------------------------------------ training

  Future<Workout> _workoutFrom(Map<String, dynamic> p, String source) async => Workout(
    name: p['name'] as String,
    notes: p['notes'] as String? ?? '',
    source: source,
    exercises: await _proposed.forWorkout(p['exercises'], source),
  );

  Future<CommitResult> _sessions(Map<String, dynamic> p, String source) async {
    final bmr = await currentBmr(settings, body);
    final save = SaveCompletedSessionUseCase(sessions, const EstimateSessionKcalUseCase());
    final list = ProposalPayloads.included(p['sessions']);
    for (final s in list) {
      final start = DateTime.parse(s['started_at'] as String);
      final sets = await _proposed.forSession(s['exercises'], source, start);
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
    return CommitResult(ProposalKind.sessionLog, count: list.length);
  }
}

final proposalCommitterProvider = Provider<ProposalCommitter>(
  (ref) => ProposalCommitterImpl(
    db: ref.watch(appDatabaseProvider),
    saved: ref.watch(savedFoodRepoProvider),
    exercises: ref.watch(exerciseRepoProvider),
    workouts: ref.watch(workoutRepoProvider),
    schedule: ref.watch(scheduleRepoProvider),
    sessions: ref.watch(sessionRepoProvider),
    body: ref.watch(bodyRepoProvider),
    nutrition: ref.watch(nutritionRepoProvider),
    settings: ref.watch(settingsRepoProvider),
    records: ref.watch(recordStoreProvider),
  ),
);
