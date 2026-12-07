import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/exercises/domain/exercise_entity.dart';
import 'package:health_tracker/core/workouts/domain/workout_exercise_entity.dart';

void main() {
  const squat = Exercise(id: 1, name: 'Squat');
  const pushUp = Exercise(id: 2, name: 'Push-up', trackingType: TrackingType.reps);
  const plank = Exercise(id: 3, name: 'Plank', trackingType: TrackingType.time);
  const run = Exercise(id: 4, name: 'Run', trackingType: TrackingType.distance, unit: 'km');

  const slot = WorkoutExercise(exercise: squat, targetSets: 4, targetReps: 5, targetWeight: 100);

  test('same tracking type keeps every target', () {
    final x = slot.withExercise(squat.copyWith(name: 'Back squat'));
    expect(x.exercise.name, 'Back squat');
    expect((x.targetSets, x.targetReps, x.targetWeight), (4, 5, 100.0));
  });

  test('swap to reps-only keeps sets and reps, drops weight', () {
    final x = slot.withExercise(pushUp);
    expect((x.targetSets, x.targetReps, x.targetWeight), (4, 5, null));
  });

  test('swap to time or distance gets defaults and drops reps', () {
    final t = slot.withExercise(plank);
    expect((t.targetSets, t.targetReps, t.targetWeight, t.targetDurationSec), (4, null, null, 60));
    final d = t.withExercise(run);
    expect((d.targetSets, d.targetDurationSec, d.targetDistance), (4, null, 1.0));
  });

  test('a fresh slot gets the defaults for its type', () {
    final x = const WorkoutExercise(exercise: squat).withExercise(squat);
    expect((x.targetSets, x.targetReps, x.targetWeight), (3, 10, null));
  });
}
