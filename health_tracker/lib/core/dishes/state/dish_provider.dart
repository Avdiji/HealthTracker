import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/dish_repo_impl.dart';
import '../domain/dish_entity.dart';
import '../domain/dish_usecases.dart';

final dishByIdProvider = StreamProvider.family<Dish?, int>((ref, id) => ref.watch(dishRepoProvider).watchById(id));
final dishCountProvider = StreamProvider<int>((ref) => ref.watch(dishRepoProvider).watchCount());

final saveDishProvider = Provider((ref) => SaveDishUseCase(ref.watch(dishRepoProvider)));
final duplicateDishProvider = Provider((ref) => DuplicateDishUseCase(ref.watch(dishRepoProvider)));
final deleteDishProvider = Provider((ref) => DeleteDishUseCase(ref.watch(dishRepoProvider)));
