import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/db/app_database.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../body/data/body_repo_impl.dart';
import '../../body/domain/body_entry_entity.dart';
import '../../body/domain/body_repo.dart';
import '../../dishes/data/dish_repo_impl.dart';
import '../../dishes/domain/dish_entity.dart';
import '../../dishes/domain/dish_ingredient_entity.dart';
import '../../dishes/domain/dish_repo.dart';
import '../../exercises/data/exercise_repo_impl.dart';
import '../../exercises/domain/exercise_entity.dart';
import '../../exercises/domain/exercise_repo.dart';
import '../../foods/data/food_repo_impl.dart';
import '../../foods/domain/food_entity.dart';
import '../../foods/domain/food_repo.dart';
import '../../nutrition/data/nutrition_repo_impl.dart';
import '../../nutrition/domain/energy_calculator.dart';
import '../../nutrition/domain/food_log_entry_entity.dart';
import '../../nutrition/domain/nutrition_goal_entity.dart';
import '../../nutrition/domain/nutrition_repo.dart';
import '../../plans/data/plan_repo_impl.dart';
import '../../plans/domain/plan_day_entity.dart';
import '../../plans/domain/plan_entity.dart';
import '../../plans/domain/plan_repo.dart';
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
    required this.foods,
    required this.dishes,
    required this.exercises,
    required this.workouts,
    required this.plans,
    required this.sessions,
    required this.body,
    required this.nutrition,
    required this.settings,
  });

  final AppDatabase _db;
  final FoodRepo foods;
  final DishRepo dishes;
  final ExerciseRepo exercises;
  final WorkoutRepo workouts;
  final PlanRepo plans;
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
          case ProposalKind.food:
            await foods.save(_foodFrom(p, source));
            return 'Saved ${p['name']} to my foods';
          case ProposalKind.dish:
            await dishes.save(await _dishFrom(p, source));
            return 'Saved dish ${p['name']}';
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
            return 'Saved template ${p['name']}';
          case ProposalKind.plan:
            return _plan(p, source);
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

  Future<String> _meal(Map<String, dynamic> p, String source) async {
    final meal = Meal.values.byName(p['meal'] as String);
    final day = Days.parse(p['day'] as String);
    final time = p['time'] as String?;
    final at = time == null
        ? (day.isToday ? DateTime.now() : day.add(Duration(minutes: meal.defaultMinutes)))
        : day.add(Duration(hours: int.parse(time.substring(0, 2)), minutes: int.parse(time.substring(3, 5))));
    final items = ProposalPayloads.included(p['items']);
    final entries = <FoodLogEntry>[];
    for (final i in items) {
      final food = await _resolveFood(i, source);
      final grams = (i['grams'] as num).toDouble();
      entries.add(
        FoodLogEntry(
          day: day,
          loggedAt: at,
          meal: meal,
          name: i['name'] as String,
          foodId: food.id,
          grams: grams,
          macros: _per100(i).scale(grams / 100),
          source: source == 'import' ? LogSource.import : LogSource.claude,
          groupTitle: items.length > 1 ? p['title'] as String : null,
        ),
      );
    }
    await nutrition.addAll(entries);
    return 'Logged ${entries.length} item${entries.length == 1 ? '' : 's'} to ${meal.label.toLowerCase()}';
  }

  static Macros _per100(Map<String, dynamic> i) => Macros(
    kcal: (i['kcal_per_100g'] as num).toDouble(),
    protein: (i['protein_per_100g'] as num).toDouble(),
    carbs: (i['carbs_per_100g'] as num).toDouble(),
    fat: (i['fat_per_100g'] as num).toDouble(),
  );

  /// Existing food by id or name, otherwise a new food with the item's per-100 g values.
  Future<Food> _resolveFood(Map<String, dynamic> i, String source) async {
    final id = i['food_id'] as int?;
    if (id != null) {
      final f = await foods.byId(id);
      if (f != null) return f;
    }
    final byName = await foods.byName(i['name'] as String);
    if (byName != null) return byName;
    final m = _per100(i);
    final food = Food(
      name: i['name'] as String,
      kcal100: m.kcal,
      protein100: m.protein,
      carbs100: m.carbs,
      fat100: m.fat,
      source: FoodSource.values.asNameMap()[source] ?? FoodSource.claude,
    );
    return food.copyWith(id: await foods.save(food));
  }

  static Food _foodFrom(Map<String, dynamic> p, String source) => Food(
    name: p['name'] as String,
    brand: p['brand'] as String? ?? '',
    barcode: p['barcode'] as String?,
    kcal100: (p['kcal_per_100g'] as num).toDouble(),
    protein100: (p['protein_per_100g'] as num).toDouble(),
    carbs100: (p['carbs_per_100g'] as num).toDouble(),
    fat100: (p['fat_per_100g'] as num).toDouble(),
    servings: [
      for (final s in p['servings'] as List)
        Serving((s as Map)['label'] as String, (s['grams'] as num).toDouble()),
    ],
    source: FoodSource.values.asNameMap()[source] ?? FoodSource.claude,
  );

  Future<Dish> _dishFrom(Map<String, dynamic> p, String source) async => Dish(
    name: p['name'] as String,
    servings: (p['servings'] as num).toDouble(),
    notes: p['notes'] as String? ?? '',
    source: source,
    ingredients: [
      for (final i in ProposalPayloads.included(p['ingredients']))
        DishIngredient(food: await _resolveFood(i, source), grams: (i['grams'] as num).toDouble()),
    ],
  );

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
    defaultRestSec: p['default_rest_sec'] as int? ?? 120,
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
          restSec: e['rest_sec'] as int?,
        ),
    ],
  );

  Future<String> _plan(Map<String, dynamic> p, String source) async {
    final created = <String, Workout>{};
    for (final w in (p['workouts'] as List).cast<Map<String, dynamic>>()) {
      final workout = await _workoutFrom(w, source);
      created[workout.name.toLowerCase()] = workout.copyWith(id: await workouts.save(workout));
    }
    final days = <PlanDay>[];
    for (final d in (p['days'] as List).cast<Map<String, dynamic>>()) {
      Workout? w;
      if (d['workout_id'] != null) w = await workouts.byId(d['workout_id'] as int);
      final name = d['workout'] as String?;
      if (w == null && name != null) w = created[name.toLowerCase()] ?? await workouts.byName(name);
      if (w == null) throw StateError('Workout "${name ?? d['workout_id']}" not found for ${d['weekday']}');
      final time = d['time'] as String?;
      days.add(
        PlanDay(
          weekday: d['weekday'] as int,
          workout: w,
          timeOfDay: time == null ? null : int.parse(time.substring(0, 2)) * 60 + int.parse(time.substring(3, 5)),
        ),
      );
    }
    final plan = Plan(
      name: p['name'] as String,
      goal: p['goal'] as String? ?? '',
      startDate: Days.parse(p['start_date'] as String),
      weeks: p['weeks'] as int,
      days: days,
      source: source,
    );
    final id = await plans.save(plan);
    if (p['make_active'] == true) await plans.setActive(id);
    return 'Saved plan ${plan.name}${p['make_active'] == true ? ' as active plan' : ''}';
  }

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
          endedAt: start.add(Duration(minutes: s['duration_min'] as int)),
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
    foods: ref.watch(foodRepoProvider),
    dishes: ref.watch(dishRepoProvider),
    exercises: ref.watch(exerciseRepoProvider),
    workouts: ref.watch(workoutRepoProvider),
    plans: ref.watch(planRepoProvider),
    sessions: ref.watch(sessionRepoProvider),
    body: ref.watch(bodyRepoProvider),
    nutrition: ref.watch(nutritionRepoProvider),
    settings: ref.watch(settingsRepoProvider),
  ),
);
