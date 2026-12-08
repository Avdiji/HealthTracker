import '../../saved_foods/domain/saved_food_repo.dart';
import 'food_scan_repo.dart';
import 'scan_result_entity.dart';

/// Barcode → saved items → Open Food Facts (F-FS-01). Nothing is cached: the result only prefills one entry.
final class LookupBarcodeUseCase {
  const LookupBarcodeUseCase(this._saved, this._scan);
  final SavedFoodRepo _saved;
  final FoodScanRepo _scan;

  Future<ScanResult> call(String barcode) async {
    final saved = await _saved.byBarcode(barcode);
    if (saved != null) return ScanResult(barcode: barcode, saved: saved, source: ScanSource.saved);
    final product = await _scan.remoteLookup(barcode);
    return ScanResult(
      barcode: barcode,
      product: product,
      source: product == null ? ScanSource.notFound : ScanSource.openFoodFacts,
    );
  }
}
