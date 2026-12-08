import '../../nutrition/domain/macros.dart';
import '../../saved_foods/domain/saved_food_entity.dart';

enum ScanSource { saved, openFoodFacts, notFound }

/// A product found on Open Food Facts. Not stored anywhere unless the user saves the entry for later.
final class ScannedProduct {
  const ScannedProduct({required this.name, this.brand = '', required this.per100, this.servingGrams});
  final String name;
  final String brand;
  final Macros per100;
  final double? servingGrams;

  String get displayName => brand.isEmpty ? name : '$name · $brand';

  /// Default portion: one serving or 100 g.
  double get defaultGrams => servingGrams != null && servingGrams! > 0 ? servingGrams! : 100;
}

final class ScanResult {
  const ScanResult({required this.barcode, this.saved, this.product, required this.source});
  final String barcode;
  final SavedFood? saved;
  final ScannedProduct? product;
  final ScanSource source;
}
