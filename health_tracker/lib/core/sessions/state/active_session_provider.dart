import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../exercises/domain/exercise_entity.dart';
import '../../settings/state/profile_provider.dart';
import '../../training_check/state/training_check_provider.dart';
import '../../workouts/data/workout_repo_impl.dart';
import '../../workouts/domain/workout_entity.dart';
import '../../workouts/domain/workout_exercise_entity.dart';
import '../data/session_repo_impl.dart';
import '../domain/session_entity.dart';
import '../domain/session_usecases.dart';
import '../domain/set_log_entity.dart';

final runningSessionProvider = StreamProvider<Session?>((ref) => ref.watch(sessionRepoProvider).watchRunning());

/// UI state of the live logger (F-WO-04).
final class LoggerState {
  const LoggerState({
    this.sessionId,
    this.items = const [],
    this.index = 0,
    this.weight = 20,
    this.reps = 8,
    this.durationSec = 60,
    this.distance = 1,
    this.lastSets = const [],
    this.newTarget = false,
    this.busy = false,
  });

  final int? sessionId;

  /// Exercises of this session: template order first, then added ones.
  final List<WorkoutExercise> items;
  final int index;
  final double weight;
  final int reps;
  final int durationSec;
  final double distance;

  /// Sets of the same exercise from the last session ("last time 105 × 5").
  final List<SetLog> lastSets;

  /// The targets changed since this exercise was last done in this workout, so they win over [lastSets].
  final bool newTarget;
  final bool busy;

  WorkoutExercise? get current => index < items.length ? items[index] : null;

  LoggerState copyWith({
    int? sessionId,
    List<WorkoutExercise>? items,
    int? index,
    double? weight,
    int? reps,
    int? durationSec,
    double? distance,
    List<SetLog>? lastSets,
    bool? newTarget,
    bool? busy,
  }) => LoggerState(
    sessionId: sessionId ?? this.sessionId,
    items: items ?? this.items,
    index: index ?? this.index,
    weight: weight ?? this.weight,
    reps: reps ?? this.reps,
    durationSec: durationSec ?? this.durationSec,
    distance: distance ?? this.distance,
    lastSets: lastSets ?? this.lastSets,
    newTarget: newTarget ?? this.newTarget,
    busy: busy ?? this.busy,
  );
}

final class ActiveSessionNotifier extends Notifier<LoggerState> {
  @override
  LoggerState build() => const LoggerState();

  /// Starts (or resumes) a session and prepares the logger.
  Future<int> start({Workout? workout}) async {
    final id = await StartSessionUseCase(ref.read(sessionRepoProvider))(workout: workout);
    await resume(id);
    return id;
  }

  /// Rebuilds the logger state for a running session (also after an app restart).
  Future<void> resume(int sessionId) async {
    if (state.sessionId == sessionId && state.items.isNotEmpty) return;
    final s = await ref.read(sessionRepoProvider).byId(sessionId);
    if (s == null) return;
    final workout = s.workoutId == null ? null : await ref.read(workoutRepoProvider).byId(s.workoutId!);
    final items = sessionItems(s, workout);
    state = LoggerState(sessionId: sessionId, items: items);
    await goTo(continueAt(s, items), s);
  }

  /// Takes over what a widget changed in the database: logged or removed sets, or the end of the workout.
  Future<void> sync() async {
    final id = state.sessionId;
    if (id == null) return;
    final s = await ref.read(sessionRepoProvider).byId(id);
    if (s == null || !s.isRunning) {
      state = const LoggerState();
      return;
    }
    // Exercises added here that have no set yet are only known to this logger.
    final workout = s.workoutId == null ? null : await ref.read(workoutRepoProvider).byId(s.workoutId!);
    final items = sessionItems(s, workout);
    items.addAll(state.items.where((x) => !items.any((i) => i.exercise.id == x.exercise.id)).toList());
    state = state.copyWith(items: items);
    await goTo(continueAt(s, items), s);
  }

  Future<void> goTo(int index, [Session? session]) async {
    if (index < 0 || index >= state.items.length) return;
    final item = state.items[index];
    final s = session ?? await ref.read(sessionRepoProvider).byId(state.sessionId!);
    final p = await PrefillSetUseCase(ref.read(sessionRepoProvider))(s, item);
    state = state.copyWith(
      index: index,
      lastSets: p.lastSets,
      newTarget: p.newTarget,
      weight: p.weight ?? state.weight,
      reps: p.reps ?? state.reps,
      durationSec: p.durationSec ?? state.durationSec,
      distance: p.distance ?? state.distance,
    );
  }

  void setWeight(double v) => state = state.copyWith(weight: v < 0 ? 0 : v);
  void setReps(int v) => state = state.copyWith(reps: v < 0 ? 0 : v);
  void setDuration(int v) => state = state.copyWith(durationSec: v < 0 ? 0 : v);
  void setDistance(double v) => state = state.copyWith(distance: v < 0 ? 0 : v);

  /// Logs the current input as the next set. Returns the logged set.
  Future<SetLog?> logSet() async {
    final item = state.current;
    final sid = state.sessionId;
    if (item == null || sid == null || state.busy) return null;
    state = state.copyWith(busy: true);
    try {
      final s = await ref.read(sessionRepoProvider).byId(sid);
      final done = s?.sets.where((x) => x.exerciseId == item.exercise.id).length ?? 0;
      final t = item.exercise.trackingType;
      final set = await LogSetUseCase(ref.read(sessionRepoProvider))(
        sid,
        SetLog(
          exerciseId: item.exercise.id!,
          exerciseName: item.exercise.name,
          trackingType: t,
          exerciseOrder: state.index,
          setIndex: done,
          weight: t == TrackingType.repsWeight ? state.weight : null,
          reps: t == TrackingType.repsWeight || t == TrackingType.reps ? state.reps : null,
          durationSec: t == TrackingType.time ? state.durationSec : null,
          distance: t == TrackingType.distance ? state.distance : null,
        ),
      );
      return set;
    } finally {
      state = state.copyWith(busy: false);
    }
  }

  Future<void> deleteSet(SetLog set) => ref.read(sessionRepoProvider).deleteSet(set.id!);

  Future<void> addExercise(Exercise e) async {
    final items = [...state.items, WorkoutExercise(exercise: e, targetReps: 10)];
    state = state.copyWith(items: items);
    await goTo(items.length - 1);
  }

  Future<Session> finish({String? notes}) async {
    final sid = state.sessionId!;
    final done = await FinishSessionUseCase(ref.read(sessionRepoProvider), const EstimateSessionKcalUseCase())(
      sid,
      bmr: ref.read(currentBmrProvider),
      notes: notes,
    );
    state = const LoggerState();
    unawaited(ref.read(trainingCheckRunnerProvider).afterWorkout(done));
    return done;
  }

  Future<void> discard() async {
    final sid = state.sessionId;
    if (sid != null) await ref.read(sessionRepoProvider).delete(sid);
    state = const LoggerState();
  }
}

final activeSessionProvider = NotifierProvider<ActiveSessionNotifier, LoggerState>(ActiveSessionNotifier.new);
