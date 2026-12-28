import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/exercises/domain/exercise_entity.dart';
import 'package:health_tracker/core/nutrition/domain/food_log_entry_entity.dart';
import 'package:health_tracker/core/progress/domain/progress_usecases.dart';
import 'package:health_tracker/core/progress/domain/training_week_entity.dart';
import 'package:health_tracker/core/sessions/domain/session_entity.dart';
import 'package:health_tracker/core/sessions/domain/set_log_entity.dart';
import 'package:health_tracker/core/workouts/domain/workout_entity.dart';
import 'package:health_tracker/core/workouts/domain/workout_exercise_entity.dart';

void main() {
  test('sets per category follow the category order and skip empty ones', () {
    WorkoutExercise x(ExerciseCategory k, int sets) => WorkoutExercise(
      exercise: Exercise(name: k.name, category: k),
      targetSets: sets,
    );
    final w = Workout(
      name: 'Mix',
      exercises: [x(ExerciseCategory.core, 2), x(ExerciseCategory.push, 4), x(ExerciseCategory.push, 3)],
    );
    expect(w.setsByCategory, [(ExerciseCategory.push, 7), (ExerciseCategory.core, 2)]);
  });

  test('history weeks: empty weeks included, split by category and metric, days as dots', () {
    Session s(DateTime at, List<int> exerciseIds) => Session(
      name: 'S',
      startedAt: at,
      endedAt: at,
      kcalBurned: 30.0 * exerciseIds.length,
      sets: [
        for (final (i, id) in exerciseIds.indexed)
          SetLog(
            exerciseId: id,
            exerciseName: '$id',
            trackingType: TrackingType.reps,
            exerciseOrder: 0,
            setIndex: i,
            reps: 5,
          ),
      ],
    );
    // Mon 28 Dec 2026; Sun 27 Dec belongs to the week before.
    final sessions = [
      s(DateTime(2026, 12, 28, 18), [1, 1]),
      s(DateTime(2026, 12, 27, 18), [1]),
      s(DateTime(2026, 12, 21), [1, 2, 9]),
      s(DateTime(2026, 12, 7), [1]),
    ];
    final walk = ActivityEntry(day: DateTime(2026, 12, 22), name: 'Walk', kcal: 100);
    final weeks = trainingWeeks(sessions, [walk], until: DateTime(2026, 12, 28), count: 4);
    expect(weeks.map((w) => w.sessions.fold(0, (a, s) => a + s.sets.length)), [1, 0, 4, 2]);
    expect(weeks[1].isEmpty, isTrue);
    expect(weeks[2].workoutsPerDay, [1, 0, 0, 0, 0, 0, 1]);

    const categories = {1: ExerciseCategory.push, 2: ExerciseCategory.legs};
    expect(weeks[2].split(TrainingMetric.sets, categories), [
      (ExerciseCategory.legs, 1.0),
      (ExerciseCategory.push, 2.0),
      (ExerciseCategory.other, 1.0),
    ]);
    expect(weeks[2].split(TrainingMetric.energy, categories), [
      (ExerciseCategory.legs, 30.0),
      (ExerciseCategory.push, 60.0),
      (ExerciseCategory.other, 30.0),
      (null, 100.0),
    ]);
  });

  test('sparkline series: best value per finished session, oldest first, capped', () {
    Session s(int day, List<double> kg, {bool running = false}) => Session(
      name: 'S',
      startedAt: DateTime(2026, 1, day),
      endedAt: running ? null : DateTime(2026, 1, day, 1),
      sets: [
        for (final (i, w) in kg.indexed)
          SetLog(
            exerciseId: 1,
            exerciseName: 'Bench',
            trackingType: TrackingType.repsWeight,
            exerciseOrder: 0,
            setIndex: i,
            weight: w,
            reps: 5,
          ),
      ],
    );
    final newestFirst = [
      s(4, [20], running: true),
      s(3, [60, 70]),
      s(2, [65, 60]),
      s(1, [50]),
    ];
    expect(exerciseSeries(newestFirst), {
      1: [50, 65, 70],
    });
    expect(exerciseSeries(newestFirst, max: 2), {
      1: [65, 70],
    });
  });
}
