import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/exercises/domain/exercise_entity.dart';
import 'package:health_tracker/core/sessions/domain/session_entity.dart';
import 'package:health_tracker/core/sessions/domain/session_usecases.dart';
import 'package:health_tracker/core/sessions/domain/set_log_entity.dart';

SetLog _set(TrackingType t, {int? sec, double? km}) => SetLog(
  exerciseId: 1,
  exerciseName: 'X',
  trackingType: t,
  exerciseOrder: 0,
  setIndex: 0,
  weight: t == TrackingType.repsWeight ? 100 : null,
  reps: t == TrackingType.repsWeight ? 5 : null,
  durationSec: sec,
  distance: km,
);

void main() {
  const estimate = EstimateSessionKcalUseCase();
  const bmr = 1800.0;

  Session session(List<SetLog> sets, {Duration took = Duration.zero}) {
    final start = DateTime(2026, 12, 7, 18);
    return Session(name: 'W', startedAt: start, endedAt: start.add(took), sets: sets);
  }

  test('estimated from sets, not from the clock', () {
    final sets = List.generate(18, (_) => _set(TrackingType.repsWeight));
    final quick = estimate(session(sets), bmr: bmr);
    final slow = estimate(session(sets, took: const Duration(hours: 3)), bmr: bmr);
    // 18 sets × 2.5 min × (5 − 1) MET × 1800 / 24 / 60 = 225 kcal
    expect(quick, closeTo(225, 0.01));
    expect(slow, quick);
  });

  test('no sets → nothing burned', () {
    expect(estimate(session(const []), bmr: bmr), 0);
  });

  test('timed and distance sets count their own effort, at least one set', () {
    // 30 min run at (7.5 − 1) MET: 6.5 × 75 × 0.5 = 243.75
    expect(estimate(session([_set(TrackingType.time, sec: 1800)]), bmr: bmr), closeTo(243.75, 0.01));
    // 5 km × 6 min/km = 30 min → same
    expect(estimate(session([_set(TrackingType.distance, km: 5)]), bmr: bmr), closeTo(243.75, 0.01));
    // A 30 s plank still counts as one set: 2.5 min at the cardio MET.
    expect(estimate(session([_set(TrackingType.time, sec: 30)]), bmr: bmr), closeTo(6.5 * 75 * 2.5 / 60, 0.01));
  });
}
