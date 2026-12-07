import '../../foods/domain/food_entity.dart';

abstract interface class FoodScanRepo {
  /// Looks a barcode up on Open Food Facts; null when unknown.
  Future<Food?> remoteLookup(String barcode);
}
