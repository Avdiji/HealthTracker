import '../../foods/domain/food_repo.dart';
import 'food_scan_repo.dart';
import 'scan_result_entity.dart';

/// Barcode → my foods → Open Food Facts; remote hits are cached as foods (F-FS-01).
final class LookupBarcodeUseCase {
  const LookupBarcodeUseCase(this._foods, this._scan);
  final FoodRepo _foods;
  final FoodScanRepo _scan;

  Future<ScanResult> call(String barcode) async {
    final local = await _foods.byBarcode(barcode);
    if (local != null) return ScanResult(barcode: barcode, food: local, source: ScanSource.myFoods);
    final remote = await _scan.remoteLookup(barcode);
    if (remote == null) return ScanResult(barcode: barcode, source: ScanSource.notFound);
    final id = await _foods.save(remote);
    return ScanResult(
      barcode: barcode,
      food: remote.copyWith(id: id),
      source: ScanSource.openFoodFacts,
    );
  }
}
