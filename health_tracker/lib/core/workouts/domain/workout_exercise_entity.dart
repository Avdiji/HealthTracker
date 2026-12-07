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
    this.restSec,
  });

  final Exercise exercise;
  final int targetSets;
  final int? targetReps;
  final double? targetWeight;
  final int? targetDurationSec;
  final double? targetDistance;

  /// Null = workout default.
  final int? restSec;

  /// "4 × 5 · 105 kg · rest 3:00"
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
    if (restSec != null) parts.add('rest ${formatDuration(restSec!)}');
    return parts.join(' · ');
  }

  WorkoutExercise copyWith({
    Exercise? exercise,
    int? targetSets,
    int? targetReps,
    double? targetWeight,
    int? targetDurationSec,
    double? targetDistance,
    int? restSec,
    bool clearWeight = false,
    bool clearRest = false,
  }) => WorkoutExercise(
    exercise: exercise ?? this.exercise,
    targetSets: targetSets ?? this.targetSets,
    targetReps: targetReps ?? this.targetReps,
    targetWeight: clearWeight ? null : targetWeight ?? this.targetWeight,
    targetDurationSec: targetDurationSec ?? this.targetDurationSec,
    targetDistance: targetDistance ?? this.targetDistance,
    restSec: clearRest ? null : restSec ?? this.restSec,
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
    if (restSec != null) 'rest_sec': restSec,
  };
}
