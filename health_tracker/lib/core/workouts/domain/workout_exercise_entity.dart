import '../../../utils/extensions/num_ext.dart';
import '../../exercises/domain/exercise_entity.dart';

/// One exercise inside a workout template, with its targets (F-WO-02).
final class WorkoutExercise {
  const WorkoutExercise({
    required this.exercise,
    this.targetSets = 3,
    this.targetReps,
    this.targetWeight,
    this.targetDurationSec,
    this.targetDistance,
  });

  final Exercise exercise;
  final int targetSets;
  final int? targetReps;
  final double? targetWeight;
  final int? targetDurationSec;
  final double? targetDistance;

  /// "4 × 5 · 105 kg"
  String summary({String weightUnit = 'kg', double Function(double)? weightOut}) {
    final parts = <String>[];
    switch (exercise.trackingType) {
      case TrackingType.repsWeight:
      case TrackingType.reps:
        parts.add('$targetSets × ${targetReps ?? '–'}');
        if (targetWeight != null && exercise.trackingType == TrackingType.repsWeight) {
          parts.add('${(weightOut?.call(targetWeight!) ?? targetWeight!).trim} $weightUnit');
        }
      case TrackingType.time:
        parts.add('$targetSets × ${targetDurationSec == null ? '–' : formatDuration(targetDurationSec!)}');
      case TrackingType.distance:
        parts.add('$targetSets × ${targetDistance?.trim ?? '–'} ${exercise.unit}');
    }
    return parts.join(' · ');
  }

  /// The same slot with [e] in it: sets are kept, targets that fit [e]'s tracking type are kept,
  /// the others are dropped and missing ones get defaults (10 reps, 60 s, 1 km).
  WorkoutExercise withExercise(Exercise e) {
    final t = e.trackingType;
    final reps = t == TrackingType.repsWeight || t == TrackingType.reps;
    return WorkoutExercise(
      exercise: e,
      targetSets: targetSets,
      targetReps: reps ? targetReps ?? 10 : null,
      targetWeight: t == TrackingType.repsWeight ? targetWeight : null,
      targetDurationSec: t == TrackingType.time ? targetDurationSec ?? 60 : null,
      targetDistance: t == TrackingType.distance ? targetDistance ?? 1 : null,
    );
  }

  WorkoutExercise copyWith({
    Exercise? exercise,
    int? targetSets,
    int? targetReps,
    double? targetWeight,
    int? targetDurationSec,
    double? targetDistance,
    bool clearWeight = false,
  }) => WorkoutExercise(
    exercise: exercise ?? this.exercise,
    targetSets: targetSets ?? this.targetSets,
    targetReps: targetReps ?? this.targetReps,
    targetWeight: clearWeight ? null : targetWeight ?? this.targetWeight,
    targetDurationSec: targetDurationSec ?? this.targetDurationSec,
    targetDistance: targetDistance ?? this.targetDistance,
  );

  Map<String, dynamic> toJson() => {
    'exercise_id': exercise.id,
    'name': exercise.name,
    'tracking_type': exercise.trackingType.name,
    'sets': targetSets,
    if (targetReps != null) 'reps': targetReps,
    if (targetWeight != null) 'weight_kg': targetWeight,
    if (targetDurationSec != null) 'duration_sec': targetDurationSec,
    if (targetDistance != null) 'distance': targetDistance,
  };
}
