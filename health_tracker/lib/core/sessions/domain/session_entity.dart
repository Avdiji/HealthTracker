import 'dart:math' as math;

import '../../../utils/extensions/iterable_ext.dart';

import 'set_log_entity.dart';

/// A set left out on purpose while a workout runs (F-HW-02). Only says where to go on; it is never part of the log.
final class SkippedSet {
  const SkippedSet({required this.exerciseId, required this.after});
  final int exerciseId;

  /// Id of the newest set when this one was skipped, 0 when there was none. Tells what came last, for undo.
  final int after;
}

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
    this.skips = const [],
  });

  /// Stored when no name was given; shown in the current language.
  static const defaultName = 'Workout';

  /// A single exercise is logged as a session without a name and goes by the name of its exercise (F-WO-16).
  static String nameFor(String name, Iterable<String> exercises) =>
      name == defaultName && exercises.length == 1 ? exercises.first : name;

  /// The same for a session as JSON: a proposal, an import or a record.
  static String nameOf(Map<dynamic, dynamic> s) => nameFor(s['name'] as String, [
    for (final e in s['exercises'] as List? ?? const []) (e as Map)['name'] as String? ?? '',
  ]);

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

  /// Oldest first; only while the workout is running.
  final List<SkippedSet> skips;

  bool get isRunning => endedAt == null;

  /// Logged on its own, without a workout around it.
  bool get isSingleExercise => !isRunning && workoutId == null && name == defaultName && byExercise.length == 1;
  double get volume => sets.fold(0, (a, s) => a + s.volume);
  int loggedOf(int exerciseId) => sets.where((s) => s.exerciseId == exerciseId).length;

  /// Sets of an exercise that are dealt with: logged or skipped.
  int doneOf(int exerciseId) => loggedOf(exerciseId) + skips.where((s) => s.exerciseId == exerciseId).length;

  int get _lastSetId => sets.fold(0, (a, s) => math.max(a, s.id ?? 0));

  /// Whether the last thing that happened was a skip.
  bool get lastWasSkip => skips.isNotEmpty && skips.last.after >= _lastSetId;

  SkippedSet skipOf(int exerciseId) => SkippedSet(exerciseId: exerciseId, after: _lastSetId);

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
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt ?? this.endedAt,
    kcalBurned: kcalBurned ?? this.kcalBurned,
    kcalManual: kcalManual ?? this.kcalManual,
    notes: notes ?? this.notes,
    sets: sets ?? this.sets,
    source: source,
    skips: skips,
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
