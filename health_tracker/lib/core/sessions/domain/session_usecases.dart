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

/// What the logger starts the next set of an exercise with.
typedef SetPrefill = ({
  double? weight,
  int? reps,
  int? durationSec,
  double? distance,
  List<SetLog> lastSets,
  bool newTarget,
});

/// Prefills the next set: from the set just logged, else from a new target, else from the last workout, else from the
/// target. Used by the logger and by the workout widget.
final class PrefillSetUseCase {
  const PrefillSetUseCase(this._repo);
  final SessionRepo _repo;

  Future<SetPrefill> call(Session? s, WorkoutExercise item) async {
    final last = await _repo.lastSetsFor(item.exercise.id!, excludeSessionId: s?.id);
    final done = s?.sets.where((x) => x.exerciseId == item.exercise.id).toList() ?? const <SetLog>[];
    final from = done.isNotEmpty ? done.last : (last.isNotEmpty ? last.first : null);
    final workoutId = s?.workoutId;
    final newTarget = workoutId != null && await IsNewTargetUseCase(_repo)(workoutId, item);
    // The first set starts from a new target, the next ones from what was just logged.
    final useTarget = newTarget && done.isEmpty;
    T? pick<T>(T? logged, T? target) => useTarget ? target ?? logged : logged ?? target;
    return (
      weight: pick(from?.weight, item.targetWeight),
      reps: pick(from?.reps, item.targetReps),
      durationSec: pick(from?.durationSec, item.targetDurationSec),
      distance: pick(from?.distance, item.targetDistance),
      lastSets: last,
      newTarget: newTarget,
    );
  }
}

/// Exercises of a running session: the ones of its workout first, then others that were logged.
List<WorkoutExercise> sessionItems(Session s, Workout? workout) => [
  ...?workout?.exercises,
  for (final g in s.byExercise)
    if (!(workout?.exercises.any((i) => i.exercise.id == g.first.exerciseId) ?? false))
      WorkoutExercise(
        exercise: Exercise(id: g.first.exerciseId, name: g.first.exerciseName, trackingType: g.first.trackingType),
      ),
];

int _setsOf(Session s, WorkoutExercise i) => s.sets.where((x) => x.exerciseId == i.exercise.id).length;

/// Where to go on: at the exercise of the last set while it has open sets, else at the next one that has.
int continueAt(Session s, List<WorkoutExercise> items) {
  if (items.isEmpty) return 0;
  var at = 0;
  if (s.sets.isNotEmpty) {
    final last = s.sets.reduce((a, b) => (a.id ?? 0) > (b.id ?? 0) ? a : b);
    at = items.indexWhere((i) => i.exercise.id == last.exerciseId);
    if (at < 0) at = 0;
  }
  for (var n = 0; n < items.length; n++) {
    final i = (at + n) % items.length;
    if (_setsOf(s, items[i]) < items[i].targetSets) return i;
  }
  return at;
}

/// Whether every set of the workout is logged. Never for a session without one: nobody said how much it should be.
bool isComplete(Session s, Workout? workout) =>
    workout != null && workout.exercises.isNotEmpty && workout.exercises.every((i) => _setsOf(s, i) >= i.targetSets);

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
