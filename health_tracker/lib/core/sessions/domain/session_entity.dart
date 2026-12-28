import '../../../utils/extensions/iterable_ext.dart';
import '../../exercises/domain/exercise_entity.dart';
import 'set_log_entity.dart';

/// A logged workout (F-WO-04 / F-WO-05).
final class Session {
  const Session({
    this.id,
    required this.name,
    this.workoutId,
    required this.startedAt,
    this.endedAt,
    this.kcalBurned,
    this.kcalManual = false,
    this.notes = '',
    this.sets = const [],
    this.source = 'manual',
  });

  final int? id;
  final String name;
  final int? workoutId;
  final DateTime startedAt;
  final DateTime? endedAt;
  final double? kcalBurned;
  final bool kcalManual;
  final String notes;
  final List<SetLog> sets;
  final String source;

  bool get isRunning => endedAt == null;
  double get volume => sets.fold(0, (a, s) => a + s.volume);
  int get prCount => sets.where((s) => s.isPr).length;

  /// Sets grouped by exercise, in session order.
  List<List<SetLog>> get byExercise {
    final g = sets.groupBy((s) => s.exerciseOrder);
    final keys = g.keys.toList()..sort();
    return [for (final k in keys) g[k]!..sort((a, b) => a.setIndex.compareTo(b.setIndex))];
  }

  /// Logged sets per category, in the order of [ExerciseCategory]. [categories] is by exercise id; exercises that
  /// are gone from the library count as other.
  List<(ExerciseCategory, int)> setsByCategory(Map<int, ExerciseCategory> categories) {
    final g = sets.groupBy((s) => categories[s.exerciseId] ?? ExerciseCategory.other);
    return [
      for (final k in ExerciseCategory.values)
        if (g[k] != null) (k, g[k]!.length),
    ];
  }

  Session copyWith({
    int? id,
    String? name,
    DateTime? startedAt,
    DateTime? endedAt,
    double? kcalBurned,
    bool? kcalManual,
    String? notes,
    List<SetLog>? sets,
  }) => Session(
    id: id ?? this.id,
    name: name ?? this.name,
    workoutId: workoutId,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt ?? this.endedAt,
    kcalBurned: kcalBurned ?? this.kcalBurned,
    kcalManual: kcalManual ?? this.kcalManual,
    notes: notes ?? this.notes,
    sets: sets ?? this.sets,
    source: source,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'started_at': startedAt.toIso8601String(),
    if (endedAt != null) 'ended_at': endedAt!.toIso8601String(),
    'sets': sets.length,
    if (kcalBurned != null) 'kcal_burned': kcalBurned!.round(),
    if (notes.isNotEmpty) 'notes': notes,
    'exercises': [
      for (final g in byExercise)
        {'exercise_id': g.first.exerciseId, 'name': g.first.exerciseName, 'sets': g.map((s) => s.toJson()).toList()},
    ],
  };
}
