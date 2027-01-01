import '../../../utils/extensions/num_ext.dart';
import '../../exercises/domain/exercise_entity.dart';

/// One logged set.
final class SetLog {
  const SetLog({
    this.id,
    required this.exerciseId,
    required this.exerciseName,
    required this.trackingType,
    required this.exerciseOrder,
    required this.setIndex,
    this.weight,
    this.reps,
    this.durationSec,
    this.distance,
    this.isPr = false,
    this.loggedAt,
  });

  final int? id;
  final int exerciseId;
  final String exerciseName;
  final TrackingType trackingType;
  final int exerciseOrder;
  final int setIndex;
  final double? weight;
  final int? reps;
  final int? durationSec;
  final double? distance;
  final bool isPr;
  final DateTime? loggedAt;

  double get volume => (weight ?? 0) * (reps ?? 0);

  /// Comparable score: higher is better. Used for PR detection.
  double get score => switch (trackingType) {
    TrackingType.repsWeight => (weight ?? 0) * 1000 + (reps ?? 0),
    TrackingType.reps => (reps ?? 0).toDouble(),
    TrackingType.time => (durationSec ?? 0).toDouble(),
    TrackingType.distance => distance ?? 0,
  };

  /// Compact form for summaries: "105×5".
  String get compact => switch (trackingType) {
    TrackingType.repsWeight => '${(weight ?? 0).trim}×${reps ?? 0}',
    TrackingType.reps => '${reps ?? 0}',
    TrackingType.time => formatDuration(durationSec ?? 0),
    TrackingType.distance => (distance ?? 0).trim,
  };

  SetLog copyWith({
    int? id,
    double? weight,
    int? reps,
    int? durationSec,
    double? distance,
    bool? isPr,
    int? setIndex,
  }) => SetLog(
    id: id ?? this.id,
    exerciseId: exerciseId,
    exerciseName: exerciseName,
    trackingType: trackingType,
    exerciseOrder: exerciseOrder,
    setIndex: setIndex ?? this.setIndex,
    weight: weight ?? this.weight,
    reps: reps ?? this.reps,
    durationSec: durationSec ?? this.durationSec,
    distance: distance ?? this.distance,
    isPr: isPr ?? this.isPr,
    loggedAt: loggedAt,
  );

  /// The same values for another set, without what belongs to this one.
  SetLog copyAsNew() => SetLog(
    exerciseId: exerciseId,
    exerciseName: exerciseName,
    trackingType: trackingType,
    exerciseOrder: exerciseOrder,
    setIndex: setIndex,
    weight: weight,
    reps: reps,
    durationSec: durationSec,
    distance: distance,
  );

  Map<String, dynamic> toJson() => {
    if (weight != null) 'weight_kg': weight,
    if (reps != null) 'reps': reps,
    if (durationSec != null) 'duration_sec': durationSec,
    if (distance != null) 'distance': distance,
    if (isPr) 'pr': true,
  };
}
