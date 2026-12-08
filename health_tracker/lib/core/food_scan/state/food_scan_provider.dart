import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../saved_foods/data/saved_food_repo_impl.dart';
import '../data/food_scan_repo_impl.dart';
import '../domain/food_scan_usecases.dart';

final lookupBarcodeProvider = Provider(
  (ref) => LookupBarcodeUseCase(ref.watch(savedFoodRepoProvider), ref.watch(foodScanRepoProvider)),
);
