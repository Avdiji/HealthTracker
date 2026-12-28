import 'food_log_entry_entity.dart';
import 'nutrition_goal_entity.dart';

abstract interface class NutritionRepo {
  Stream<List<FoodLogEntry>> watchRange(DateTime from, DateTime to);
  Future<List<FoodLogEntry>> getRange(DateTime from, DateTime to);
  Future<FoodLogEntry?> byId(int id);
  Future<int> add(FoodLogEntry entry);
  Future<void> addAll(List<FoodLogEntry> entries);
  Future<void> update(FoodLogEntry entry);
  Future<void> delete(int id);

  Stream<NutritionGoal?> watchGoal();
  Future<NutritionGoal?> getGoal();
  Future<void> saveGoal(NutritionGoal goal);

  Stream<List<ActivityEntry>> watchActivities(DateTime from, DateTime to);
  Future<List<ActivityEntry>> getActivities(DateTime from, DateTime to);
  Future<ActivityEntry?> activityById(int id);
  Future<void> addActivity(ActivityEntry a);
  Future<void> updateActivity(ActivityEntry a);
  Future<void> deleteActivity(int id);
}
