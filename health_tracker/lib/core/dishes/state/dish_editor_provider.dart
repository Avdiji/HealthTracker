import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../foods/domain/food_entity.dart';
import '../domain/dish_entity.dart';
import '../domain/dish_ingredient_entity.dart';

/// Editable working copy of a dish (ViewModel of the dish editor).
final class DishEditorNotifier extends Notifier<Dish> {
  @override
  Dish build() => const Dish(name: '');

  void load(Dish d) => state = d;
  void rename(String n) => state = state.copyWith(name: n);
  void setServings(double s) => state = state.copyWith(servings: s <= 0 ? 1 : s);
  void toggleFavorite() => state = state.copyWith(favorite: !state.favorite);
  void add(Food f, double grams) => state = state.copyWith(
    ingredients: [
      ...state.ingredients,
      DishIngredient(food: f, grams: grams),
    ],
  );
  void setGrams(int i, double g) =>
      state = state.copyWith(ingredients: [...state.ingredients]..[i] = state.ingredients[i].copyWith(grams: g));
  void removeAt(int i) => state = state.copyWith(ingredients: [...state.ingredients]..removeAt(i));
}

final dishEditorProvider = NotifierProvider.autoDispose<DishEditorNotifier, Dish>(DishEditorNotifier.new);
