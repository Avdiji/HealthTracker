import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/exercises/domain/exercise_entity.dart';
import 'package:health_tracker/core/progress/domain/progress_usecases.dart';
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
