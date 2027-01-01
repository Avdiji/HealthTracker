import 'schedule_entity.dart';
import 'workout_plan_entity.dart';

abstract interface class ScheduleRepo {
  Stream<Schedule> watch();
  Future<Schedule> get();

  /// Replaces the plan of one workout; null removes it, also from the order.
  Future<void> savePlan(int workoutId, WorkoutPlan? plan);

  /// Replaces the order; null removes it. Workouts in it lose their own plan.
  Future<void> saveOrder(WorkoutOrder? order);

  Future<void> saveChange(PlanChange change);
}
