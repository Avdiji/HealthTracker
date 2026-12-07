import '../../../utils/extensions/iterable_ext.dart';
import 'set_log_entity.dart';

/// A logged workout (F-WO-04 / F-WO-05).
final class Session {
  const Session({
    this.id,
    required this.name,
    this.workoutId,
    this.planId,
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
  final int? planId;
  final DateTime startedAt;
  final DateTime? endedAt;
  final double? kcalBurned;
  final bool kcalManual;
  final String notes;
  final List<SetLog> sets;
  final String source;

  bool get isRunning => endedAt == null;
  int get durationMin => (endedAt ?? DateTime.now()).difference(startedAt).inMinutes;
  double get volume => sets.fold(0, (a, s) => a + s.volume);
  int get prCount => sets.where((s) => s.isPr).length;

  /// Sets grouped by exercise, in session order.
  List<List<SetLog>> get byExercise {
    final g = sets.groupBy((s) => s.exerciseOrder);
    final keys = g.keys.toList()..sort();
    return [for (final k in keys) g[k]!..sort((a, b) => a.setIndex.compareTo(b.setIndex))];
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
    planId: planId,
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
    'duration_min': durationMin,
    if (kcalBurned != null) 'kcal_burned': kcalBurned!.round(),
    if (notes.isNotEmpty) 'notes': notes,
    'exercises': [
      for (final g in byExercise)
        {'exercise_id': g.first.exerciseId, 'name': g.first.exerciseName, 'sets': g.map((s) => s.toJson()).toList()},
    ],
  };
}
