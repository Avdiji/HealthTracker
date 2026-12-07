import 'plan_entity.dart';

abstract interface class PlanRepo {
  Stream<List<Plan>> watchAll();
  Stream<Plan?> watchActive();
  Future<List<Plan>> getAll();
  Future<Plan?> getActive();
  Future<Plan?> byId(int id);
  Future<int> save(Plan plan);
  Future<void> setActive(int? id);
  Future<void> delete(int id);
}
