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

final class ExerciseProgress {
  const ExerciseProgress({required this.points, required this.records, this.best, this.bestAt, this.change = 0});
  final List<ProgressPoint> points;
  final List<PersonalRecord> records;
  final SetLog? best;
  final DateTime? bestAt;
  final double change;
}

/// Per-session series for one exercise (F-PR-01) plus its records (F-PR-02).
final class GetExerciseProgressUseCase {
  const GetExerciseProgressUseCase(this._sessions);
  final SessionRepo _sessions;

  Future<ExerciseProgress> call(int exerciseId, ProgressMetric metric, {DateTime? from}) async {
    final all = await _sessions.setsForExercise(exerciseId);
    final inRange = from == null ? all : all.where((d) => !d.at.isBefore(from)).toList();
    final bySession = inRange.groupBy((d) => d.sessionId);
    final points = <ProgressPoint>[];
    for (final sets in bySession.values) {
      final at = sets.first.at;
      final v = switch (metric) {
        ProgressMetric.max => sets.map((d) => mainValue(d.set)).reduce((a, b) => a > b ? a : b),
        ProgressMetric.volume => sets.fold<double>(0, (a, d) => a + d.set.volume),
        ProgressMetric.e1rm => sets.map((d) => d.set.e1rm ?? mainValue(d.set)).reduce((a, b) => a > b ? a : b),
      };
      points.add(ProgressPoint(at, v));
    }
    points.sort((a, b) => a.at.compareTo(b.at));
    DatedSet? best;
    for (final d in inRange) {
      if (best == null || d.set.score >= best.set.score) best = d;
    }
    final records = [
      for (final d in all.reversed.where((d) => d.set.isPr))
        PersonalRecord(set: d.set, at: d.at, sessionName: d.sessionName),
    ];
    final change = points.length < 2 ? 0.0 : points.last.value - points.first.value;
    return ExerciseProgress(points: points, records: records, best: best?.set, bestAt: best?.at, change: change);
  }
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
      out.add(
        ExerciseTrend(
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

/// Logged sets per calendar week (Monday first) for the last [weeks] weeks, oldest first, this week last.
List<int> weeklySets(Iterable<Session> sessions, DateTime today, {int weeks = 8}) {
  DateTime monday(DateTime d) => DateTime(d.year, d.month, d.day - d.weekday + 1);
  final counts = <DateTime, int>{};
  for (final s in sessions) {
    counts.update(monday(s.startedAt), (n) => n + s.sets.length, ifAbsent: () => s.sets.length);
  }
  final now = monday(today);
  return [for (var i = weeks - 1; i >= 0; i--) counts[DateTime(now.year, now.month, now.day - 7 * i)] ?? 0];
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
