import 'dish_entity.dart';

abstract interface class DishRepo {
  Stream<List<Dish>> watchAll();
  Stream<Dish?> watchById(int id);
  Stream<int> watchCount();
  Future<List<Dish>> getAll();
  Future<List<Dish>> search(String query);
  Future<Dish?> byId(int id);
  Future<int> save(Dish dish);
  Future<void> delete(int id);
  Future<void> markUsed(int id);
}
