import '../../../utils/extensions/date_ext.dart';
import '../../../utils/extensions/iterable_ext.dart';
import '../../exercises/domain/exercise_entity.dart';
import '../../sessions/domain/session_repo.dart';
import '../../sessions/domain/set_log_entity.dart';

/// Everything one exercise added up to: in one workout, or over a range.
final class ExerciseTotals {
  const ExerciseTotals({
    this.workouts = 0,
    this.sets = 0,
    this.reps = 0,
    this.volume = 0,
    this.durationSec = 0,
    this.distance = 0,
    this.perWeek = 0,
    this.lastAt,
  });

  factory ExerciseTotals.of(List<DatedSet> sets, {DateTime? from, required DateTime now}) {
    if (sets.isEmpty) return const ExerciseTotals();
    final workouts = sets.map((d) => d.sessionId).toSet().length;
    final first = sets.map((d) => d.at).reduce((a, b) => a.isBefore(b) ? a : b);
    // From the start of the range, but not from before the exercise was done at all. Less than a week counts as one.
    final start = from != null && from.isAfter(first) ? from : first;
    final days = start.dateOnly.daysUntil(now.dateOnly) + 1;
    return ExerciseTotals(
      workouts: workouts,
      sets: sets.length,
      reps: sets.fold(0, (a, d) => a + (d.set.reps ?? 0)),
      volume: sets.fold(0, (a, d) => a + d.set.volume),
      durationSec: sets.fold(0, (a, d) => a + (d.set.durationSec ?? 0)),
      distance: sets.fold(0, (a, d) => a + (d.set.distance ?? 0)),
      perWeek: workouts / (days < 7 ? 1 : days / 7),
      lastAt: sets.map((d) => d.at).reduce((a, b) => a.isAfter(b) ? a : b),
    );
  }

  final int workouts;
  final int sets;
  final int reps;
  final double volume;
  final int durationSec;
  final double distance;
  final double perWeek;
  final DateTime? lastAt;

  /// The total that counts for an exercise of [type].
  double main(TrackingType type) => switch (type) {
    TrackingType.repsWeight => volume,
    TrackingType.reps => reps.toDouble(),
    TrackingType.time => durationSec.toDouble(),
    TrackingType.distance => distance,
  };

  Map<String, dynamic> toJson() => {
    'workouts': workouts,
    'workouts_per_week': double.parse(perWeek.toStringAsFixed(1)),
    'sets': sets,
    if (reps > 0) 'reps': reps,
    if (volume > 0) 'volume_kg': double.parse(volume.toStringAsFixed(1)),
    if (durationSec > 0) 'duration_sec': durationSec,
    if (distance > 0) 'distance': double.parse(distance.toStringAsFixed(2)),
    if (lastAt != null) 'last_done': lastAt!.dayKey,
  };
}

/// The workout in which the most was done of one exercise.
final class BestWorkout {
  const BestWorkout(this.totals, this.at, this.sessionId, this.sessionName);
  final ExerciseTotals totals;
  final DateTime at;
  final int sessionId;
  final String sessionName;
}

/// All-time records of one exercise and its totals in a range (F-PR-08). A record keeps the day it was first reached.
final class ExerciseStats {
  const ExerciseStats({this.bestSet, this.maxReps, this.bestWorkout, this.repMaxes = const [], required this.totals});

  factory ExerciseStats.of(List<DatedSet> sets, {DateTime? from, DateTime? now}) {
    final today = now ?? DateTime.now();
    final type = sets.firstOrNull?.set.trackingType;
    final hasReps = type == TrackingType.repsWeight || type == TrackingType.reps;
    BestWorkout? best;
    for (final s in sets.groupBy((d) => d.sessionId).values) {
      final t = ExerciseTotals.of(s, now: today);
      if (t.main(type!) > (best?.totals.main(type) ?? 0)) {
        best = BestWorkout(t, s.first.at, s.first.sessionId, s.first.sessionName);
      }
    }
    return ExerciseStats(
      bestSet: _best(sets, (s) => s.score),
      // The heavier one of two sets with the same reps.
      maxReps: hasReps ? _best(sets, (s) => (s.reps ?? 0) * 10000 + (s.weight ?? 0)) : null,
      bestWorkout: best,
      repMaxes: [
        if (type == TrackingType.repsWeight)
          for (final n in repSteps)
            if (_best(sets.where((d) => (d.set.reps ?? 0) >= n && (d.set.weight ?? 0) > 0), (s) => s.score)
                case final d?)
              (n, d),
      ],
      totals: ExerciseTotals.of(
        from == null ? sets : sets.where((d) => !d.at.isBefore(from)).toList(),
        from: from,
        now: today,
      ),
    );
  }

  static const repSteps = [1, 3, 5, 8, 10, 12];

  final DatedSet? bestSet;

  /// Only for exercises counted in reps.
  final DatedSet? maxReps;
  final BestWorkout? bestWorkout;

  /// The heaviest set with at least that many reps; only for weights.
  final List<(int, DatedSet)> repMaxes;
  final ExerciseTotals totals;

  static DatedSet? _best(Iterable<DatedSet> sets, double Function(SetLog s) score) {
    DatedSet? best;
    for (final d in sets) {
      if (score(d.set) > (best == null ? 0 : score(best.set))) best = d;
    }
    return best;
  }

  /// For the AI: records of all time, totals of the range.
  Map<String, dynamic> toJson() => {
    'records': {
      if (bestSet != null) 'best_set': _dated(bestSet!),
      if (maxReps != null) 'max_reps': _dated(maxReps!),
      if (bestWorkout != null)
        'best_workout': {
          'date': bestWorkout!.at.dayKey,
          ...bestWorkout!.totals.toJson()..removeWhere((k, _) => k.startsWith('workouts') || k == 'last_done'),
        },
      if (repMaxes.isNotEmpty)
        'heaviest_by_min_reps': [
          for (final (n, d) in repMaxes) {'min_reps': n, ..._dated(d)},
        ],
    },
    'totals': totals.toJson(),
  };

  static Map<String, dynamic> _dated(DatedSet d) => {'date': d.at.dayKey, ...d.set.toJson()..remove('pr')};
}
