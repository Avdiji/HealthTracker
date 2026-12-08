import 'scan_result_entity.dart';

abstract interface class FoodScanRepo {
  /// Looks a barcode up on Open Food Facts; null when unknown.
  Future<ScannedProduct?> remoteLookup(String barcode);
}
