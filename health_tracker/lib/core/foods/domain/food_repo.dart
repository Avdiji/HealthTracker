import 'food_entity.dart';

abstract interface class FoodRepo {
  Stream<List<Food>> watchAll();
  Stream<int> watchCount();
  Future<List<Food>> search(String query, {int limit = 50});
  Future<List<Food>> recent({int limit = 30});
  Future<Food?> byId(int id);
  Future<Food?> byBarcode(String barcode);
  Future<Food?> byName(String name);

  /// Inserts or updates; returns the id.
  Future<int> save(Food food);
  Future<void> delete(int id);
  Future<void> markUsed(int id);
}
