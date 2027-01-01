import 'dart:math' as math;

import '../../exercises/domain/exercise_entity.dart';
import '../../nutrition/domain/energy_calculator.dart';
import '../../workouts/domain/workout_entity.dart';
import '../../workouts/domain/workout_exercise_entity.dart';
import 'session_entity.dart';
import 'session_repo.dart';
import 'set_log_entity.dart';

/// Starts a session from a workout or empty. Returns the running session if one exists.
final class StartSessionUseCase {
  const StartSessionUseCase(this._repo);
  final SessionRepo _repo;

  Future<int> call({Workout? workout, String? name}) async {
    final running = await _repo.getRunning();
    if (running != null) return running.id!;
    return _repo.insert(
      Session(name: workout?.name ?? name ?? Session.defaultName, workoutId: workout?.id, startedAt: DateTime.now()),
    );
  }
}

/// Whether the targets of an exercise changed since it was last done in that workout: nobody has trained with them yet.
final class IsNewTargetUseCase {
  const IsNewTargetUseCase(this._repo);
  final SessionRepo _repo;

  Future<bool> call(int workoutId, WorkoutExercise item) async {
    final changed = item.targetsChangedAt;
    if (changed == null) return false;
    final last = await _repo.lastDoneIn(workoutId, item.exercise.id!);
    return last == null || changed.isAfter(last);
  }
}

/// Logs a set and flags it as a personal record if it beats every earlier set (F-PR-02).
final class LogSetUseCase {
  const LogSetUseCase(this._repo);
  final SessionRepo _repo;

  Future<SetLog> call(int sessionId, SetLog set) async {
    final history = await _repo.setsForExercise(set.exerciseId);
    final best = history.isEmpty ? null : history.map((d) => d.set.score).reduce((a, b) => a > b ? a : b);
    // The very first set of an exercise is a baseline, not a record.
    final isPr = best != null && set.score > best;
    final logged = set.copyWith(isPr: isPr);
    final id = await _repo.addSet(sessionId, logged);
    return logged.copyWith(id: id);
  }
}

/// Burn estimate from the logged sets, not from the clock (F-WO-06), personalised with the BMR.
/// A set counts as [EnergyCalculator.minutesPerSet] of work (pause included) at the strength MET.
/// Timed and distance sets count their own effort at the cardio MET, but never less than one set.
final class EstimateSessionKcalUseCase {
  const EstimateSessionKcalUseCase();

  double call(Session s, {required double bmr}) => s.sets.fold(0.0, (a, x) => a + _set(x, bmr));

  static double _set(SetLog x, double bmr) {
    const perSet = EnergyCalculator.minutesPerSet;
    return switch (x.trackingType) {
      TrackingType.time => EnergyCalculator.workoutKcal(
        bmr: bmr,
        minutes: math.max((x.durationSec ?? 0) / 60, perSet),
        met: EnergyCalculator.metCardio,
      ),
      TrackingType.distance => EnergyCalculator.workoutKcal(
        bmr: bmr,
        minutes: math.max((x.distance ?? 0) * EnergyCalculator.minutesPerKm, perSet),
        met: EnergyCalculator.metCardio,
      ),
      TrackingType.repsWeight ||
      TrackingType.reps => EnergyCalculator.workoutKcal(bmr: bmr, minutes: perSet, met: EnergyCalculator.metStrength),
    };
  }
}

final class FinishSessionUseCase {
  const FinishSessionUseCase(this._repo, this._estimate);
  final SessionRepo _repo;
  final EstimateSessionKcalUseCase _estimate;

  Future<Session> call(int sessionId, {required double bmr, String? notes}) async {
    final s = await _repo.byId(sessionId);
    if (s == null) throw StateError('Session $sessionId not found');
    final end = DateTime.now();
    final done = s.copyWith(
      endedAt: end,
      notes: notes ?? s.notes,
      kcalBurned: s.kcalManual ? s.kcalBurned : _estimate(s, bmr: bmr).roundToDouble(),
    );
    await _repo.update(done);
    return done;
  }
}

final class UpdateSessionUseCase {
  const UpdateSessionUseCase(this._repo);
  final SessionRepo _repo;

  Future<void> call(Session s) => _repo.update(s);
}

final class DeleteSessionUseCase {
  const DeleteSessionUseCase(this._repo);
  final SessionRepo _repo;

  Future<void> call(int id) => _repo.delete(id);
}

/// Saves a complete, already finished session (imports and approved proposals) and recomputes PR flags.
final class SaveCompletedSessionUseCase {
  const SaveCompletedSessionUseCase(this._repo, this._estimate);
  final SessionRepo _repo;
  final EstimateSessionKcalUseCase _estimate;

  Future<int> call(Session s, {required double bmr}) async {
    final best = await _repo.bestSets();
    final scores = {for (final e in best.entries) e.key: e.value.score};
    final sets = <SetLog>[];
    for (final set in s.sets) {
      final prev = scores[set.exerciseId];
      final pr = prev != null && set.score > prev;
      if (prev == null || set.score > prev) scores[set.exerciseId] = set.score;
      sets.add(set.copyWith(isPr: pr));
    }
    final kcal = s.kcalBurned ?? _estimate(s.copyWith(sets: sets), bmr: bmr).roundToDouble();
    return _repo.insert(s.copyWith(sets: sets, kcalBurned: kcal));
  }
}
