import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/l10n.dart';
import '../../../services/client/open_food_facts/off_client_service.dart';
import '../../nutrition/domain/macros.dart';
import '../domain/food_scan_repo.dart';
import '../domain/scan_result_entity.dart';

final class FoodScanRepoImpl implements FoodScanRepo {
  const FoodScanRepoImpl(this._off);
  final OffClientService _off;

  @override
  Future<ScannedProduct?> remoteLookup(String barcode) async {
    final p = await _off.lookup(barcode, language: L10n.language.name);
    if (p == null) return null;
    return ScannedProduct(
      name: p.name,
      brand: p.brand,
      per100: Macros(kcal: p.kcal100, protein: p.protein100, carbs: p.carbs100, fat: p.fat100),
      servingGrams: p.servingGrams,
    );
  }
}

final foodScanRepoProvider = Provider<FoodScanRepo>((ref) => FoodScanRepoImpl(ref.watch(offClientServiceProvider)));
