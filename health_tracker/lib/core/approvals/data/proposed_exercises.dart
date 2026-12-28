import '../../exercises/domain/exercise_entity.dart';
import '../../exercises/domain/exercise_repo.dart';
import '../../sessions/domain/set_log_entity.dart';
import '../../workouts/domain/workout_exercise_entity.dart';

/// Exercises inside approved payloads: matched by id, then by name, else added to the library.
final class ProposedExercises {
  const ProposedExercises(this._repo);
  final ExerciseRepo _repo;

  Future<Exercise> resolve(Map<String, dynamic> e, String source) async {
    final id = e['exercise_id'] as int?;
    if (id != null) {
      final ex = await _repo.byId(id);
      if (ex != null) return ex;
    }
    final byName = await _repo.byName(e['name'] as String);
    if (byName != null) return byName;
    final ex = Exercise.fromJson(e, source: source);
    return ex.copyWith(id: await _repo.save(ex));
  }

  Future<List<WorkoutExercise>> forWorkout(Object? list, String source) async => [
    for (final e in (list as List).cast<Map<String, dynamic>>())
      WorkoutExercise(
        exercise: await resolve(e, source),
        targetSets: e['sets'] as int? ?? 3,
        targetReps: e['reps'] as int?,
        targetWeight: (e['weight_kg'] as num?)?.toDouble(),
        targetDurationSec: e['duration_sec'] as int?,
        targetDistance: (e['distance'] as num?)?.toDouble(),
      ),
  ];

  Future<List<SetLog>> forSession(Object? list, String source, DateTime at) async {
    final sets = <SetLog>[];
    for (final (order, e) in (list as List).cast<Map<String, dynamic>>().indexed) {
      final ex = await resolve(e, source);
      for (final (i, set) in (e['sets'] as List).cast<Map<String, dynamic>>().indexed) {
        sets.add(
          SetLog(
            exerciseId: ex.id!,
            exerciseName: ex.name,
            trackingType: ex.trackingType,
            exerciseOrder: order,
            setIndex: i,
            weight: (set['weight_kg'] as num?)?.toDouble(),
            reps: set['reps'] as int?,
            durationSec: set['duration_sec'] as int?,
            distance: (set['distance'] as num?)?.toDouble(),
            loggedAt: at,
          ),
        );
      }
    }
    return sets;
  }
}
