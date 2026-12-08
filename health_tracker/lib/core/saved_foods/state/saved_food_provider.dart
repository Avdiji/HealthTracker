import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/saved_food_repo_impl.dart';
import '../domain/saved_food_entity.dart';
import '../domain/saved_food_usecases.dart';

final savedFoodsProvider = StreamProvider<List<SavedFood>>((ref) => ref.watch(savedFoodRepoProvider).watchAll());

final saveSavedFoodProvider = Provider((ref) => SaveSavedFoodUseCase(ref.watch(savedFoodRepoProvider)));
final deleteSavedFoodProvider = Provider((ref) => DeleteSavedFoodUseCase(ref.watch(savedFoodRepoProvider)));
