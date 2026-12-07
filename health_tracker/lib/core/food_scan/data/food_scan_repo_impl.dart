import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/client/open_food_facts/off_client_service.dart';
import '../../foods/domain/food_entity.dart';
import '../domain/food_scan_repo.dart';

final class FoodScanRepoImpl implements FoodScanRepo {
  const FoodScanRepoImpl(this._off);
  final OffClientService _off;

  @override
  Future<Food?> remoteLookup(String barcode) async {
    final p = await _off.lookup(barcode);
    if (p == null) return null;
    return Food(
      name: p.name,
      brand: p.brand,
      kcal100: p.kcal100,
      protein100: p.protein100,
      carbs100: p.carbs100,
      fat100: p.fat100,
      barcode: barcode,
      source: FoodSource.off,
      servings: [
        if (p.servingGrams != null && p.servingGrams! > 0)
          Serving(
            p.servingLabel == null ? '1 serving · ${p.servingGrams!.round()} g' : '${p.servingLabel}',
            p.servingGrams!,
          ),
      ],
    );
  }
}

final foodScanRepoProvider = Provider<FoodScanRepo>((ref) => FoodScanRepoImpl(ref.watch(offClientServiceProvider)));
