import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/exercises/data/exercise_repo_impl.dart';
import 'package:health_tracker/core/exercises/domain/exercise_entity.dart';
import 'package:health_tracker/core/schedule/data/schedule_repo_impl.dart';
import 'package:health_tracker/core/schedule/domain/workout_plan_entity.dart';
import 'package:health_tracker/core/sessions/data/session_repo_impl.dart';
import 'package:health_tracker/core/sessions/domain/session_entity.dart';
import 'package:health_tracker/core/sessions/domain/session_repo.dart';
import 'package:health_tracker/core/sessions/domain/session_usecases.dart';
import 'package:health_tracker/core/workouts/data/workout_repo_impl.dart';
import 'package:health_tracker/core/workouts/domain/workout_entity.dart';
import 'package:health_tracker/core/workouts/domain/workout_exercise_entity.dart';
import 'package:health_tracker/services/db/app_database.dart';
import 'package:health_tracker/utils/extensions/date_ext.dart';

import '../helpers/test_container.dart';

/// Logging workouts on past days and correcting logged ones (F-WO-15).
void main() {
  late ProviderContainer c;
  late AppDatabase db;
  late SessionRepo repo;
  late SaveLogUseCase save;
  late Exercise bench;
  const bmr = 1800.0;
  final today = Days.today;

  setUp(() async {
    (c, db) = testContainer();
    repo = c.read(sessionRepoProvider);
    save = SaveLogUseCase(repo, const EstimateSessionKcalUseCase());
    final exercises = c.read(exerciseRepoProvider);
    bench = (await exercises.byId(await exercises.save(const Exercise(name: 'Bench'))))!;
  });
  tearDown(() => disposeAll(c, db));

  LoggedExercise sets(List<double> kg, [Exercise? e]) => (
    exercise: e ?? bench,
    sets: [for (final w in kg) DraftLogUseCase.newSet(e ?? bench).copyWith(weight: w, reps: 5)],
  );
  Future<Session> log(int daysAgo, List<LoggedExercise> items) async {
    final day = today.addDays(-daysAgo);
    final id = await save(
      Session(name: 'W', startedAt: day),
      items,
      day: day,
      bmr: bmr,
    );
    return (await repo.byId(id))!;
  }

  test('a new workout lands on its day, finished and with kcal from its sets', () async {
    final s = await log(3, [
      sets([60, 65]),
      (exercise: bench, sets: const []),
    ]);
    expect(s.startedAt, today.addDays(-3).add(const Duration(hours: 12)));
    expect(s.isRunning, isFalse);
    expect(s.kcalBurned, const EstimateSessionKcalUseCase()(s, bmr: bmr).roundToDouble());
    expect(s.sets.map((x) => (x.exerciseOrder, x.setIndex, x.weight)), [(0, 0, 60.0), (0, 1, 65.0)]);
  });

  test('a running workout is not touched', () async {
    final running = await StartSessionUseCase(repo)(name: 'Now');
    await log(1, [
      sets([60]),
    ]);
    expect((await repo.getRunning())!.id, running);
  });

  test('records follow the days, not the order of logging', () async {
    final later = await log(1, [
      sets([80]),
    ]);
    final record = await log(0, [
      sets([90]),
    ]);
    expect((await repo.byId(record.id!))!.prCount, 1);
    // Backdated: heavier than what came after it, and the first one of all.
    final first = await log(5, [
      sets([95]),
    ]);
    expect(first.prCount, 0, reason: 'the first set is a baseline');
    expect((await repo.byId(later.id!))!.prCount, 0);
    expect((await repo.byId(record.id!))!.prCount, 0);
  });

  test('correcting: added exercise, changed set and another day', () async {
    final exercises = c.read(exerciseRepoProvider);
    final row = (await exercises.byId(await exercises.save(const Exercise(name: 'Row'))))!;
    final s = await log(2, [
      sets([60, 60]),
    ]);
    final day = today.addDays(-4);
    await save(
      s,
      [
        (exercise: bench, sets: [s.sets.first, s.sets.last.copyWith(weight: 70)]),
        sets([40], row),
      ],
      day: day,
      bmr: bmr,
    );
    final x = (await repo.byId(s.id!))!;
    expect(x.startedAt, day.add(const Duration(hours: 12)));
    expect(x.sets.map((e) => (e.exerciseName, e.weight, e.isPr)), [
      ('Bench', 60.0, false),
      ('Bench', 70.0, true),
      ('Row', 40.0, false),
    ]);
    expect(x.kcalBurned, greaterThan(s.kcalBurned!));
  });

  test('kcal entered by hand stay', () async {
    final s = await log(2, [
      sets([60]),
    ]);
    await repo.update(s.copyWith(kcalBurned: 321, kcalManual: true));
    await save(
      (await repo.byId(s.id!))!,
      [
        sets([60, 60, 60]),
      ],
      day: today.addDays(-2),
      bmr: bmr,
    );
    expect((await repo.byId(s.id!))!.kcalBurned, 321);
  });

  test('never in the future', () async {
    final now = today.addDays(1).subtract(const Duration(hours: 14));
    final id = await save(
      Session(name: 'W', startedAt: today.addDays(-1)),
      [
        sets([60]),
      ],
      day: today.addDays(-1),
      bmr: bmr,
      now: now,
    );
    final s = (await repo.byId(id))!;
    final early = today.add(const Duration(hours: 7));
    await save(s, [(exercise: bench, sets: s.sets)], day: today, bmr: bmr, now: early);
    expect((await repo.byId(id))!.startedAt, early);
  });

  test('a saved workout starts with the last sets, or its targets; logging it settles the missed day', () async {
    final workouts = c.read(workoutRepoProvider), plans = c.read(scheduleRepoProvider);
    await workouts.save(
      Workout(
        name: 'Push',
        exercises: [WorkoutExercise(exercise: bench, targetReps: 8, targetWeight: 50)],
      ),
    );
    final push = (await workouts.byName('Push'))!;
    final draft = DraftLogUseCase(repo);
    expect((await draft(push)).single.sets.map((s) => (s.weight, s.reps)), List.filled(3, (50.0, 8)));

    final missed = today.addDays(-1);
    await plans.savePlan(push.id!, WeekdaysPlan(days: {missed.weekday}, since: today.addDays(-3)));
    expect((await plans.get()).open(today).single.isMissed(today), isTrue);
    await save(
      Session(name: 'Push', workoutId: push.id, startedAt: missed),
      [
        sets([55, 60]),
      ],
      day: missed,
      bmr: bmr,
    );
    expect((await plans.get()).open(today), isEmpty);
    expect((await draft(push)).single.sets.map((s) => s.weight), [55, 60, 60]);
  });
}
