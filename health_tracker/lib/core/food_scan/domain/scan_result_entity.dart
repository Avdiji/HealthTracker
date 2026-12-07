import '../../foods/domain/food_entity.dart';

enum ScanSource { myFoods, openFoodFacts, notFound }

final class ScanResult {
  const ScanResult({required this.barcode, this.food, required this.source});
  final String barcode;
  final Food? food;
  final ScanSource source;
}
