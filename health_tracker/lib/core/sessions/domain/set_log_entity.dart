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

  /// Estimated one-rep max (Epley).
  double? get e1rm => weight == null || reps == null || reps == 0 ? null : weight! * (1 + reps! / 30);

  /// Comparable score: higher is better. Used for PR detection.
  double get score => switch (trackingType) {
    TrackingType.repsWeight => (weight ?? 0) * 1000 + (reps ?? 0),
    TrackingType.reps => (reps ?? 0).toDouble(),
    TrackingType.time => (durationSec ?? 0).toDouble(),
    TrackingType.distance => distance ?? 0,
  };

  /// "107.5 kg × 5" / "9 reps" / "1:30" / "2 km". Weight passes through [w] for unit conversion.
  String label({String Function(double kg)? w, String unit = 'kg', String distanceUnit = 'km'}) =>
      switch (trackingType) {
        TrackingType.repsWeight => '${w?.call(weight ?? 0) ?? (weight ?? 0).trim} $unit × ${reps ?? 0}',
        TrackingType.reps => '${reps ?? 0} reps',
        TrackingType.time => formatDuration(durationSec ?? 0),
        TrackingType.distance => '${(distance ?? 0).trim} $distanceUnit',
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

  Map<String, dynamic> toJson() => {
    if (weight != null) 'weight_kg': weight,
    if (reps != null) 'reps': reps,
    if (durationSec != null) 'duration_sec': durationSec,
    if (distance != null) 'distance': distance,
    if (isPr) 'pr': true,
  };
}
