import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/exercises/domain/exercise_entity.dart';
import 'package:health_tracker/core/progress/domain/exercise_stats_entity.dart';
import 'package:health_tracker/core/progress/domain/progress_point_entity.dart';
import 'package:health_tracker/core/progress/domain/progress_usecases.dart';
import 'package:health_tracker/core/sessions/domain/session_repo.dart';
import 'package:health_tracker/core/sessions/domain/set_log_entity.dart';

DatedSet _set(int day, TrackingType type, {double? kg, int? reps, int? sec, double? km}) => DatedSet(
  SetLog(
    exerciseId: 1,
    exerciseName: 'X',
    trackingType: type,
    exerciseOrder: 0,
    setIndex: 0,
    weight: kg,
    reps: reps,
    durationSec: sec,
    distance: km,
  ),
  DateTime(2027, 1, day, 18),
  day,
  'Workout $day',
);

DatedSet w(int day, double kg, int reps) => _set(day, TrackingType.repsWeight, kg: kg, reps: reps);

void main() {
  final now = DateTime(2027, 1, 28, 20);
  final sets = [w(1, 100, 5), w(1, 100, 5), w(8, 105, 1), w(8, 60, 20), w(15, 105, 1), w(15, 90, 8), w(22, 80, 8)];

  test('records: the heaviest set, most reps and most volume, on the day they were first reached', () {
    final s = ExerciseStats.of(sets, now: now);
    expect((s.bestSet!.set.compact, s.bestSet!.at.day), ('105×1', 8));
    expect((s.maxReps!.set.compact, s.maxReps!.at.day), ('60×20', 8));
    expect((s.bestWorkout!.totals.volume, s.bestWorkout!.sessionId), (1305, 8));
  });

  test('rep maxes: heaviest weight for at least n reps, steps never reached are left out', () {
    List<(int, String)> maxes(List<DatedSet> l) => [
      for (final (n, d) in ExerciseStats.of(l, now: now).repMaxes) (n, d.set.compact),
    ];
    expect(maxes(sets), [(1, '105×1'), (3, '100×5'), (5, '100×5'), (8, '90×8'), (10, '60×20'), (12, '60×20')]);
    expect(maxes([w(1, 50, 4)]), [(1, '50×4'), (3, '50×4')]);
  });

  test('totals follow the range, records do not', () {
    final s = ExerciseStats.of(sets, from: DateTime(2027, 1, 15), now: now);
    expect(s.bestSet!.at.day, 8);
    final t = s.totals;
    expect((t.workouts, t.sets, t.reps, t.volume, t.lastAt!.day), (2, 3, 17, 1465, 22));
    expect(t.perWeek, 1);
    final all = ExerciseStats.of(sets, now: now).totals;
    expect((all.workouts, all.perWeek), (4, 1));
    expect(ExerciseStats.of([w(28, 50, 5)], now: now).totals.perWeek, 1, reason: 'not seven in the first week');
  });

  test('other exercises only get what fits', () {
    final reps = ExerciseStats.of([
      _set(1, TrackingType.reps, reps: 12),
      _set(2, TrackingType.reps, reps: 10),
      _set(2, TrackingType.reps, reps: 9),
    ], now: now);
    expect((reps.maxReps!.set.reps, reps.bestWorkout!.totals.reps, reps.repMaxes.length), (12, 19, 0));
    final time = ExerciseStats.of([_set(1, TrackingType.time, sec: 90), _set(1, TrackingType.time, sec: 60)], now: now);
    expect((time.bestSet!.set.durationSec, time.maxReps, time.bestWorkout!.totals.durationSec), (90, null, 150));
    final none = ExerciseStats.of(const [], now: now);
    expect((none.bestSet, none.bestWorkout, none.totals.workouts), (null, null, 0));
  });

  test('chart: one point per workout for every metric', () {
    List<double> of(ProgressMetric m) => [for (final p in ExerciseProgress.of(sets, m).points) p.value];
    expect(of(ProgressMetric.max), [100, 105, 105, 80]);
    expect(of(ProgressMetric.volume), [1000, 1305, 825, 640]);
    expect(of(ProgressMetric.reps), [5, 20, 8, 8]);
    expect(ExerciseProgress.of(sets, ProgressMetric.reps, from: DateTime(2027, 1, 15)).points, hasLength(2));
  });
}
