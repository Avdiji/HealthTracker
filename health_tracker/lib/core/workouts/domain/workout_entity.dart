import 'workout_exercise_entity.dart';

/// Workout template: ordered exercises with targets (F-WO-02).
final class Workout {
  const Workout({
    this.id,
    required this.name,
    this.notes = '',
    this.defaultRestSec = 120,
    this.exercises = const [],
    this.source = 'manual',
  });

  final int? id;
  final String name;
  final String notes;
  final int defaultRestSec;
  final List<WorkoutExercise> exercises;
  final String source;

  /// Rough duration: ~45 s per set plus rest between sets.
  int get estimatedMinutes {
    var sec = 0;
    for (final e in exercises) {
      sec += e.targetSets * (45 + (e.restSec ?? defaultRestSec));
    }
    return ((sec / 60) / 5).round() * 5;
  }

  Workout copyWith({int? id, String? name, String? notes, int? defaultRestSec, List<WorkoutExercise>? exercises}) =>
      Workout(
        id: id ?? this.id,
        name: name ?? this.name,
        notes: notes ?? this.notes,
        defaultRestSec: defaultRestSec ?? this.defaultRestSec,
        exercises: exercises ?? this.exercises,
        source: source,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    if (notes.isNotEmpty) 'notes': notes,
    'default_rest_sec': defaultRestSec,
    'exercises': exercises.map((e) => e.toJson()).toList(),
  };
}
