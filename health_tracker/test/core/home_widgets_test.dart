import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/body/data/body_repo_impl.dart';
import 'package:health_tracker/core/body/domain/body_entry_entity.dart';
import 'package:health_tracker/core/exercises/data/exercise_repo_impl.dart';
import 'package:health_tracker/core/exercises/domain/exercise_entity.dart';
import 'package:health_tracker/core/home_widgets/data/widget_snapshot.dart';
import 'package:health_tracker/core/home_widgets/domain/home_widget_entity.dart';
import 'package:health_tracker/core/home_widgets/domain/muscle.dart';
import 'package:health_tracker/core/home_widgets/state/widget_actions.dart';
import 'package:health_tracker/core/nutrition/data/nutrition_repo_impl.dart';
import 'package:health_tracker/core/nutrition/domain/food_log_entry_entity.dart';
import 'package:health_tracker/core/nutrition/domain/nutrition_goal_entity.dart';
import 'package:health_tracker/core/schedule/data/schedule_repo_impl.dart';
import 'package:health_tracker/core/schedule/domain/workout_plan_entity.dart';
import 'package:health_tracker/core/sessions/data/session_repo_impl.dart';
import 'package:health_tracker/core/sessions/domain/session_entity.dart';
import 'package:health_tracker/core/sessions/domain/set_log_entity.dart';
import 'package:health_tracker/core/sessions/state/active_session_provider.dart';
import 'package:health_tracker/core/settings/data/settings_repo_impl.dart';
import 'package:health_tracker/core/settings/domain/app_settings_entity.dart';
import 'package:health_tracker/core/settings/domain/user_profile_entity.dart';
import 'package:health_tracker/core/workouts/data/workout_repo_impl.dart';
import 'package:health_tracker/core/workouts/domain/workout_entity.dart';
import 'package:health_tracker/core/workouts/domain/workout_exercise_entity.dart';
import 'package:health_tracker/l10n/l10n.dart';
import 'package:health_tracker/services/db/app_database.dart';
import 'package:health_tracker/utils/extensions/date_ext.dart';
import 'package:health_tracker/utils/formatters/units.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/test_container.dart';

/// "Lower B" (squat 2 × 6 at 100 kg, plank 1 × 60 s), planned for every day.
Future<({int workout, int squat, int plank})> _seed(ProviderContainer c) async {
  final ex = c.read(exerciseRepoProvider);
  final squat = await ex.save(
    const Exercise(name: 'Back squat', muscleGroups: ['quads', 'glutes'], category: ExerciseCategory.legs),
  );
  final plank = await ex.save(
    const Exercise(name: 'Plank', category: ExerciseCategory.core, trackingType: TrackingType.time),
  );
  final workout = await c
      .read(workoutRepoProvider)
      .save(
        Workout(
          name: 'Lower B',
          exercises: [
            WorkoutExercise(exercise: (await ex.byId(squat))!, targetSets: 2, targetReps: 6, targetWeight: 100),
            WorkoutExercise(exercise: (await ex.byId(plank))!, targetSets: 1, targetDurationSec: 60),
          ],
        ),
      );
  await c
      .read(scheduleRepoProvider)
      .savePlan(workout, WeekdaysPlan(days: const {1, 2, 3, 4, 5, 6, 7}, since: Days.today));
  await c.read(nutritionRepoProvider).saveGoal(const NutritionGoal(kcal: 2400, protein: 160));
  await c
      .read(settingsRepoProvider)
      .saveProfile(UserProfile(birthDate: DateTime(1990), sex: Sex.male, heightCm: 180, weightKg: 82));
  return (workout: workout, squat: squat, plank: plank);
}

Uri _save(String action, Map<String, Object> q) => Uri(
  scheme: WidgetActions.scheme,
  host: 'save',
  path: '/$action',
  queryParameters: q.map((k, v) => MapEntry(k, '$v')),
);

void main() {
  late ProviderContainer c;
  late AppDatabase db;
  setUp(() async {
    await initializeDateFormatting();
    L10n.use(const Locale('en'));
    (c, db) = testContainer();
  });
  tearDown(() => disposeAll(c, db));

  Future<Map<String, dynamic>> snapshot() async =>
      jsonDecode(jsonEncode(await c.read(widgetSnapshotProvider)())) as Map<String, dynamic>;
  Future<Map<String, dynamic>> workout() async => (await snapshot())['workout'] as Map<String, dynamic>;
  Future<void> act(String a, Map<String, Object> q) => c.read(widgetActionsProvider)(_save(a, q));

  test('muscle groups are found in free text, in every language', () {
    Muscle one(String s) => musclesNamed(s).single;
    expect(one('Lower back'), Muscle.lowerBack);
    expect(one('upper back'), Muscle.back);
    expect(one('Unterer Rücken'), Muscle.lowerBack);
    expect(one('Posterior deltoid'), Muscle.shoulders);
    expect(one('lateral delts'), Muscle.shoulders);
    expect(one('biceps femoris'), Muscle.hamstrings);
    expect(one('Gesäß'), Muscle.glutes);
    expect(one('Épaules'), Muscle.shoulders);
    expect(one('Cuádriceps'), Muscle.quads);
    expect(one('pettorali'), Muscle.chest);
    expect(one('Avant-bras'), Muscle.forearms);
    expect(musclesNamed('legs'), [Muscle.quads, Muscle.hamstrings, Muscle.glutes]);
    expect(musclesNamed('something'), isEmpty);
    // Unknown words fall back to the category, known ones don't.
    expect(musclesOf(const Exercise(name: 'X', muscleGroups: ['?'], category: ExerciseCategory.pull)), {
      Muscle.back,
      Muscle.biceps,
    });
    expect(musclesOf(const Exercise(name: 'X', muscleGroups: ['calves'], category: ExerciseCategory.legs)), {
      Muscle.calves,
    });
  });

  test('an empty app still has something to show', () async {
    final s = await snapshot();
    expect((s['workout'] as Map)['state'], 'none');
    expect((s['stats'] as Map)['default'], StatKey.weight);
    expect(((s['month'] as Map)['cells'] as List).length % 7, 0);
  });

  test('a whole workout runs from the widget and ends by itself', () async {
    final ids = await _seed(c);
    var w = await workout();
    expect(w['state'], 'plan');
    await act('start', {'workout': ids.workout});
    w = await workout();
    expect((w['state'], w['exerciseName'], w['weight'], w['reps'], w['target']), ('run', 'Back squat', 100, 6, 2));

    Map<String, Object> set(Map<String, dynamic> w, {double weight = 102.5, int seconds = 60}) => {
      'session': w['session'] as int,
      'exercise': w['exercise'] as int,
      'done': w['done'] as int,
      'weight': weight,
      'reps': 5,
      'seconds': seconds,
    };
    await act('set', set(w));
    await act('set', set(w)); // tapped twice
    final second = await workout();
    expect((second['done'], second['weight'], second['reps']), (1, 102.5, 5));
    await act('set', set(second));
    w = await workout();
    expect((w['exerciseName'], w['type'], w['seconds']), ('Plank', 'time', 60));
    await act('unset', {'session': w['session'] as int});
    expect((await workout())['done'], 1);
    await act('set', set(await workout()));
    await act('set', set(await workout(), seconds: 75));

    w = await workout();
    expect(w['state'], 'done');
    final s = (await c.read(sessionRepoProvider).getRange(Days.today, Days.today.addDays(1))).single;
    expect(s.sets.map((x) => (x.weight, x.reps, x.durationSec)), [
      (102.5, 5, null),
      (102.5, 5, null),
      (null, null, 75),
    ]);
    expect(s.kcalBurned, greaterThan(0));
  });

  test('sets can be skipped, and undo takes back what came last', () async {
    final ids = await _seed(c);
    await act('start', {'workout': ids.workout});
    Map<String, Object> at(Map<String, dynamic> w) => {
      'session': w['session'] as int,
      'exercise': w['exercise'] as int,
      'done': w['done'] as int,
      'weight': 100,
      'reps': 6,
      'seconds': 60,
    };
    final first = await workout();
    await act('skipSet', at(first));
    await act('skipSet', at(first)); // tapped twice
    var w = await workout();
    expect((w['exerciseName'], w['done'], w['canUndo']), ('Back squat', 1, true));
    expect(w['marks'], ['skip']);
    await act('set', at(w));
    w = await workout();
    expect((w['exerciseName'], (w['exercises'] as List).first['complete']), ('Plank', true));
    expect((w['exercises'] as List).first['progress'], '1/2');

    // The set came after the skip, so it goes first.
    final session = {'session': w['session'] as int};
    await act('unset', session);
    w = await workout();
    expect(w['exerciseName'], 'Back squat');
    expect(w['marks'], ['skip']);
    await act('unset', session);
    w = await workout();
    expect((w['done'], w['canUndo']), (0, false));
    expect(w['marks'], isEmpty);

    // Set, skip, skip: the workout is over, and only the logged set is kept.
    await act('set', at(w));
    await act('skipSet', at(await workout()));
    expect((await workout())['exerciseName'], 'Plank');
    await act('skipSet', at(await workout()));
    expect((await workout())['state'], 'done');
    final s = (await c.read(sessionRepoProvider).getRange(Days.today, Days.today.addDays(1))).single;
    expect(s.sets.single.setIndex, 0);
    expect(s.skips, isEmpty);
  });

  test('skipping everything leaves nothing behind', () async {
    final ids = await _seed(c);
    await act('start', {'workout': ids.workout});
    for (var i = 0; i < 3; i++) {
      final w = await workout();
      await act('skipSet', {
        'session': w['session'] as int,
        'exercise': w['exercise'] as int,
        'done': w['done'] as int,
      });
    }
    expect((await workout())['state'], 'plan');
    expect(await c.read(sessionRepoProvider).getRange(DateTime(2000), DateTime(2100)), isEmpty);
  });

  test('the open logger goes on behind a skipped set', () async {
    final ids = await _seed(c);
    final logger = c.read(activeSessionProvider.notifier);
    await logger.start(workout: await c.read(workoutRepoProvider).byId(ids.workout));
    final id = c.read(activeSessionProvider).sessionId!;
    for (var i = 0; i < 2; i++) {
      await act('skipSet', {'session': id, 'exercise': ids.squat, 'done': i});
    }
    await logger.sync();
    expect(c.read(activeSessionProvider).current!.exercise.name, 'Plank');
  });

  test('weights go back in the unit of the user', () async {
    final ids = await _seed(c);
    await c.read(settingsRepoProvider).saveSettings(const AppSettings(weightUnit: WeightUnit.lb, onboarded: true));
    await act('start', {'workout': ids.workout});
    final w = await workout();
    expect(w['weight'], closeTo(220.46, 0.01));
    await act('set', {'session': w['session'] as int, 'exercise': ids.squat, 'done': 0, 'weight': 225, 'reps': 5});
    final s = (await c.read(sessionRepoProvider).getRunning())!;
    expect(s.sets.single.weight, closeTo(102.06, 0.01));
  });

  test('the open logger follows what the widget logs', () async {
    final ids = await _seed(c);
    final logger = c.read(activeSessionProvider.notifier);
    await logger.start(workout: await c.read(workoutRepoProvider).byId(ids.workout));
    final id = c.read(activeSessionProvider).sessionId!;
    for (var i = 0; i < 2; i++) {
      await act('set', {'session': id, 'exercise': ids.squat, 'done': i, 'weight': 100, 'reps': 6});
    }
    await logger.sync();
    expect(c.read(activeSessionProvider).current!.exercise.name, 'Plank');
    await act('finish', {'session': id});
    await logger.sync();
    expect(c.read(activeSessionProvider).sessionId, isNull);
  });

  test('a workout that ends without a set leaves nothing behind', () async {
    final ids = await _seed(c);
    await act('start', {'workout': ids.workout});
    await act('finish', {'session': (await workout())['session'] as int});
    expect(await c.read(sessionRepoProvider).getRange(DateTime(2000), DateTime(2100)), isEmpty);
  });

  test('skip and move only act on the workout that was shown', () async {
    final ids = await _seed(c);
    final w = await workout();
    await act('skip', {'workout': ids.workout, 'planDay': '2001-01-01'});
    expect((await workout())['state'], 'plan');
    await act('move', {'workout': ids.workout, 'planDay': w['planDay'] as String, 'to': 'tomorrow'});
    final moved = await workout();
    expect((moved['state'], moved['day']), ('next', Days.today.addDays(1).dayKey));
  });

  test('sets count for every muscle of the exercise, for seven days', () async {
    final ids = await _seed(c);
    SetLog set(int i) => SetLog(
      exerciseId: ids.squat,
      exerciseName: 'Back squat',
      trackingType: TrackingType.repsWeight,
      exerciseOrder: 0,
      setIndex: i,
      weight: 100,
      reps: 5,
    );
    for (final ago in [2, 9]) {
      final at = Days.today.addDays(-ago).add(const Duration(hours: 18));
      await c
          .read(sessionRepoProvider)
          .insert(Session(name: 'Lower B', startedAt: at, endedAt: at, sets: [set(0), set(1), set(2)]));
    }
    final m = (await snapshot())['muscles'] as Map;
    expect(m['sets'], containsPair('quads', 3));
    expect(m['sets'], containsPair('glutes', 3));
    expect(m['sets'], containsPair('chest', 0));
  });

  /// Not a check: writes the files the debug gallery draws (docs/Filestructure.md §6e).
  /// `GALLERY=<folder> fvm flutter test test/core/home_widgets_test.dart --plain-name gallery`
  final gallery = Platform.environment['GALLERY'];
  test('gallery', () async {
    // With GALLERY_DAY only the file for the pictures in the widget picker is written.
    final day = DateTime.tryParse(Platform.environment['GALLERY_DAY'] ?? '');
    await _demo(c, day ?? Days.today);
    if (day != null) {
      await c.read(settingsRepoProvider).saveSettings(const AppSettings(onboarded: true));
      final s = await c.read(widgetSnapshotProvider)(now: day.add(const Duration(hours: 12)));
      File('$gallery/en_preview.json').writeAsStringSync(jsonEncode(s));
      return;
    }
    await c.read(settingsRepoProvider).saveSettings(const AppSettings(onboarded: true));
    final file = File('$gallery/health_tracker.sqlite');
    if (file.existsSync()) file.deleteSync();
    await db.customStatement('VACUUM INTO ?', [file.path]);
    final plan = (await c.read(scheduleRepoProvider).get()).focus(Days.today)!;
    for (final l in ['en', 'de', 'fr', 'es', 'it']) {
      L10n.use(Locale(l));
      Future<void> write(String state) async {
        final s = await c.read(widgetSnapshotProvider)();
        File('$gallery/${l}_$state.json').writeAsStringSync(jsonEncode(s));
      }

      await write('plan');
      await act('start', {'workout': plan.workoutId});
      await write('run0');
      final s = (await c.read(sessionRepoProvider).getRunning())!;
      final w = (await c.read(workoutRepoProvider).byId(plan.workoutId))!;
      await act('set', {
        'session': s.id!,
        'exercise': w.exercises.first.exercise.id!,
        'done': 0,
        'weight': 102.5,
        'reps': 6,
      });
      await write('run');
      await act('skipSet', {'session': s.id!, 'exercise': w.exercises.first.exercise.id!, 'done': 1});
      await write('skip');
      await act('finish', {'session': s.id!});
      await write('done');
      await c.read(sessionRepoProvider).delete(s.id!);
    }
  }, skip: gallery == null);
}

/// Three months of made-up data.
Future<void> _demo(ProviderContainer c, DateTime today) async {
  final ids = <String, int>{};
  Exercise e(String n, List<String> m, ExerciseCategory k) => Exercise(name: n, muscleGroups: m, category: k);
  final lib = [
    e('Back squat', ['quads', 'glutes'], ExerciseCategory.legs),
    e('Romanian deadlift', ['hamstrings', 'glutes', 'lower back'], ExerciseCategory.legs),
    e('Leg press', ['quads'], ExerciseCategory.legs),
    e('Calf raise', ['calves'], ExerciseCategory.legs),
    e('Cable crunch', ['abs'], ExerciseCategory.core),
    e('Bench press', ['chest', 'triceps', 'shoulders'], ExerciseCategory.push),
    e('Overhead press', ['shoulders', 'triceps'], ExerciseCategory.push),
    e('Barbell row', ['back', 'biceps'], ExerciseCategory.pull),
  ];
  for (final x in lib) {
    ids[x.name] = await c.read(exerciseRepoProvider).save(x);
  }
  Future<int> workout(String name, Map<String, (int, int, double)> ex) async => c
      .read(workoutRepoProvider)
      .save(
        Workout(
          name: name,
          exercises: [
            for (final MapEntry(:key, :value) in ex.entries)
              WorkoutExercise(
                exercise: (await c.read(exerciseRepoProvider).byId(ids[key]!))!,
                targetSets: value.$1,
                targetReps: value.$2,
                targetWeight: value.$3,
              ),
          ],
        ),
      );
  final lower = await workout('Lower B', {
    'Back squat': (4, 6, 100),
    'Romanian deadlift': (3, 8, 80),
    'Leg press': (3, 10, 160),
    'Calf raise': (3, 12, 60),
    'Cable crunch': (3, 12, 35),
  });
  final upper = await workout('Upper A', {
    'Bench press': (4, 5, 85),
    'Overhead press': (3, 8, 50),
    'Barbell row': (4, 8, 70),
  });
  var bench = 80.0, squat = 92.5;
  for (var ago = 84; ago > 0; ago -= 2) {
    final at = today.addDays(-ago).add(const Duration(hours: 18)), up = ago % 4 == 0;
    if (up && ago % 12 == 0) bench += 1.25;
    if (!up && ago % 10 == 0) squat += 1.25;
    final names = up
        ? ['Bench press', 'Overhead press', 'Barbell row']
        : ['Back squat', 'Romanian deadlift', 'Leg press'];
    await c
        .read(sessionRepoProvider)
        .insert(
          Session(
            name: up ? 'Upper A' : 'Lower B',
            workoutId: up ? upper : lower,
            startedAt: at,
            endedAt: at.add(const Duration(hours: 1)),
            kcalBurned: 220,
            sets: [
              for (final (o, n) in names.indexed)
                for (var i = 0; i < 4; i++)
                  SetLog(
                    exerciseId: ids[n]!,
                    exerciseName: n,
                    trackingType: TrackingType.repsWeight,
                    exerciseOrder: o,
                    setIndex: i,
                    weight: o == 0 ? (up ? bench : squat) : 60 + o * 10,
                    reps: 6,
                    isPr: o == 0 && i == 0 && (up ? ago % 12 == 0 : ago % 10 == 0),
                  ),
            ],
          ),
        );
  }
  await c
      .read(scheduleRepoProvider)
      .saveOrder(
        WorkoutOrder(
          slots: [
            OrderSlot(workoutId: lower, name: 'Lower B'),
            OrderSlot(workoutId: upper, name: 'Upper A'),
            const OrderSlot.rest(),
          ],
          next: 0,
          nextDay: today,
        ),
      );
  final food = c.read(nutritionRepoProvider);
  await food.saveGoal(const NutritionGoal(kcal: 2400, protein: 160));
  for (var ago = 40; ago >= 0; ago--) {
    final day = today.addDays(-ago), f = [1.0, .97, 1.15, .8, 1.02, .95, 1.05][ago % 7];
    for (final (m, k) in [(Meal.breakfast, 480), (Meal.lunch, 760), (Meal.dinner, 820), (Meal.snack, 300)]) {
      if (ago == 0 && m != Meal.breakfast) continue;
      await food.add(
        FoodLogEntry(
          day: day,
          loggedAt: day.add(const Duration(hours: 12)),
          meal: m,
          name: 'Meal',
          macros: Macros(kcal: k * f, protein: 38 * f, carbs: 60, fat: 18),
        ),
      );
    }
  }
  await c
      .read(settingsRepoProvider)
      .saveProfile(
        UserProfile(birthDate: DateTime(1990), sex: Sex.male, heightCm: 180, weightKg: 84, targetWeightKg: 80),
      );
  for (var ago = 88; ago >= 0; ago -= 4) {
    await c
        .read(bodyRepoProvider)
        .upsert(BodyEntry(day: today.addDays(-ago), weight: 82.4 + ago * .02 + (ago % 3) * .1));
  }
}
