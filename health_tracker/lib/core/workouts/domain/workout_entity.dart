import '../../exercises/domain/exercise_entity.dart';
import 'workout_exercise_entity.dart';

/// Workout template: ordered exercises with targets (F-WO-02).
final class Workout {
  const Workout({this.id, required this.name, this.notes = '', this.exercises = const [], this.source = 'manual'});

  final int? id;
  final String name;
  final String notes;
  final List<WorkoutExercise> exercises;
  final String source;

  int get totalSets => exercises.fold(0, (a, e) => a + e.targetSets);

  /// Target sets per exercise category, in the order of [ExerciseCategory]; empty categories are left out.
  List<(ExerciseCategory, int)> get setsByCategory => [
    for (final k in ExerciseCategory.values)
      if (exercises.any((e) => e.exercise.category == k))
        (k, exercises.where((e) => e.exercise.category == k).fold(0, (a, e) => a + e.targetSets)),
  ];

  Workout copyWith({int? id, String? name, String? notes, List<WorkoutExercise>? exercises}) => Workout(
    id: id ?? this.id,
    name: name ?? this.name,
    notes: notes ?? this.notes,
    exercises: exercises ?? this.exercises,
    source: source,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    if (notes.isNotEmpty) 'notes': notes,
    'exercises': exercises.map((e) => e.toJson()).toList(),
  };
}
