import '../../workouts/domain/workout_entity.dart';

/// A workout assigned to a weekday (1 = Monday … 7 = Sunday).
final class PlanDay {
  const PlanDay({required this.weekday, required this.workout, this.timeOfDay});
  final int weekday;
  final Workout workout;

  /// Minutes after midnight, optional.
  final int? timeOfDay;
}
