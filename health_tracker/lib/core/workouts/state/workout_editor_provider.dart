import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../exercises/domain/exercise_entity.dart';
import '../domain/workout_entity.dart';
import '../domain/workout_exercise_entity.dart';

/// Editable working copy of a workout template (ViewModel of the template editor).
final class WorkoutEditorNotifier extends Notifier<Workout> {
  @override
  Workout build() => const Workout(name: '');

  void load(Workout w) => state = w;
  void rename(String name) => state = state.copyWith(name: name);
  void setNotes(String notes) => state = state.copyWith(notes: notes);
  void setDefaultRest(int sec) => state = state.copyWith(defaultRestSec: sec);

  void add(Exercise e) {
    final reps = switch (e.trackingType) {
      TrackingType.repsWeight || TrackingType.reps => 10,
      _ => null,
    };
    state = state.copyWith(
      exercises: [
        ...state.exercises,
        WorkoutExercise(
          exercise: e,
          targetReps: reps,
          targetDurationSec: e.trackingType == TrackingType.time ? 60 : null,
          targetDistance: e.trackingType == TrackingType.distance ? 1 : null,
        ),
      ],
    );
  }

  void replaceAt(int i, WorkoutExercise e) => state = state.copyWith(exercises: [...state.exercises]..[i] = e);
  void removeAt(int i) => state = state.copyWith(exercises: [...state.exercises]..removeAt(i));

  /// [to] is the index after removal (ReorderableListView.onReorderItem).
  void reorder(int from, int to) {
    final l = [...state.exercises];
    final item = l.removeAt(from);
    l.insert(to, item);
    state = state.copyWith(exercises: l);
  }
}

final workoutEditorProvider = NotifierProvider.autoDispose<WorkoutEditorNotifier, Workout>(WorkoutEditorNotifier.new);
