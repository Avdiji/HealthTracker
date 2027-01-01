import '../../../utils/extensions/iterable_ext.dart';
import '../../exercises/domain/exercise_entity.dart';
import '../../sessions/domain/session_entity.dart';
import '../../sessions/domain/session_repo.dart';
import '../../sessions/domain/set_log_entity.dart';
import 'personal_record_entity.dart';
import 'progress_point_entity.dart';

/// Main value of a set for charts: weight for weighted sets, else reps / seconds / distance.
double mainValue(SetLog s) => switch (s.trackingType) {
  TrackingType.repsWeight => s.weight ?? 0,
  TrackingType.reps => (s.reps ?? 0).toDouble(),
  TrackingType.time => (s.durationSec ?? 0).toDouble(),
  TrackingType.distance => s.distance ?? 0,
};

/// Per-session series for one exercise (F-PR-01) plus its records (F-PR-02).
final class ExerciseProgress {
  const ExerciseProgress({required this.points, required this.records, this.change = 0});

  /// [all] sets of the exercise, oldest first.
  factory ExerciseProgress.of(List<DatedSet> all, ProgressMetric metric, {DateTime? from}) {
    double max(Iterable<double> v) => v.reduce((a, b) => a > b ? a : b);
    final inRange = from == null ? all : all.where((d) => !d.at.isBefore(from));
    final points = [
      for (final sets in inRange.groupBy((d) => d.sessionId).values)
        ProgressPoint(sets.first.at, switch (metric) {
          ProgressMetric.max => max(sets.map((d) => mainValue(d.set))),
          ProgressMetric.volume => sets.fold<double>(0, (a, d) => a + d.set.volume),
          ProgressMetric.reps => max(sets.map((d) => (d.set.reps ?? 0).toDouble())),
        }),
    ]..sort((a, b) => a.at.compareTo(b.at));
    return ExerciseProgress(
      points: points,
      records: [
        for (final d in all.reversed.where((d) => d.set.isPr))
          PersonalRecord(set: d.set, at: d.at, sessionName: d.sessionName),
      ],
      change: points.length < 2 ? 0 : points.last.value - points.first.value,
    );
  }

  final List<ProgressPoint> points;
  final List<PersonalRecord> records;
  final double change;
}

/// Exercise lines of the progress overview, most recently trained first.
final class GetExerciseTrendsUseCase {
  const GetExerciseTrendsUseCase(this._sessions);
  final SessionRepo _sessions;

  Future<List<ExerciseTrend>> call(DateTime from, DateTime to) async {
    final sessions = await _sessions.getRange(from, to);
    final sets = <int, List<(SetLog, DateTime)>>{};
    for (final s in sessions.reversed) {
      for (final set in s.sets) {
        (sets[set.exerciseId] ??= []).add((set, s.startedAt));
      }
    }
    final out = <ExerciseTrend>[];
    for (final e in sets.entries) {
      final list = e.value;
      var best = list.first;
      for (final x in list) {
        if (x.$1.score >= best.$1.score) best = x;
      }
      final firstDay = list.first.$2;
      final firstBest = list.where((x) => x.$2 == firstDay).map((x) => mainValue(x.$1)).reduce((a, b) => a > b ? a : b);
      final bySession = list.groupBy((x) => x.$2).entries.toList();
      out.add(
        ExerciseTrend(
          points: [
            for (final s in bySession)
              ProgressPoint(s.key, s.value.map((x) => mainValue(x.$1)).reduce((a, b) => a > b ? a : b)),
          ],
          prIndices: {
            for (final (i, s) in bySession.indexed)
              if (s.value.any((x) => x.$1.isPr)) i,
          },
          exerciseId: e.key,
          name: best.$1.exerciseName,
          best: best.$1,
          bestAt: best.$2,
          change: mainValue(best.$1) - firstBest,
        ),
      );
    }
    out.sort((a, b) => b.bestAt.compareTo(a.bestAt));
    return out;
  }
}

/// Best value per finished session for every exercise, oldest first, at most [max] points (sparklines).
Map<int, List<double>> exerciseSeries(Iterable<Session> newestFirst, {int max = 8}) {
  final out = <int, List<double>>{};
  for (final s in newestFirst.where((s) => !s.isRunning)) {
    for (final MapEntry(:key, :value) in s.sets.groupBy((x) => x.exerciseId).entries) {
      final list = out[key] ??= [];
      if (list.length < max) list.insert(0, value.map(mainValue).reduce((a, b) => a > b ? a : b));
    }
  }
  return out;
}

/// All personal records, newest first.
final class GetPersonalRecordsUseCase {
  const GetPersonalRecordsUseCase(this._sessions);
  final SessionRepo _sessions;

  Future<List<PersonalRecord>> call(DateTime from, DateTime to) async {
    final sessions = await _sessions.getRange(from, to);
    return [
      for (final s in sessions)
        for (final set in s.sets.where((x) => x.isPr)) PersonalRecord(set: set, at: s.startedAt, sessionName: s.name),
    ];
  }
}
