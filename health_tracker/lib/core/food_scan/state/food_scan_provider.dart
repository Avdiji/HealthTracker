import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../foods/data/food_repo_impl.dart';
import '../data/food_scan_repo_impl.dart';
import '../domain/food_scan_usecases.dart';

final lookupBarcodeProvider = Provider(
  (ref) => LookupBarcodeUseCase(ref.watch(foodRepoProvider), ref.watch(foodScanRepoProvider)),
);
