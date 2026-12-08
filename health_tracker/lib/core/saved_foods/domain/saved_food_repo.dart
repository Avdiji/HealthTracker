import 'saved_food_entity.dart';

abstract interface class SavedFoodRepo {
  /// Favorites first, then recently used, then by name.
  Stream<List<SavedFood>> watchAll();
  Future<List<SavedFood>> getAll();
  Future<SavedFood?> byBarcode(String barcode);

  /// Inserts or updates; returns the id.
  Future<int> save(SavedFood item);
  Future<void> delete(int id);
  Future<void> markUsed(int id);
}
