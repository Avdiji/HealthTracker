import '../../foods/domain/food_entity.dart';

final class DishIngredient {
  const DishIngredient({required this.food, required this.grams});
  final Food food;
  final double grams;

  Macros get macros => food.forGrams(grams);

  DishIngredient copyWith({Food? food, double? grams}) =>
      DishIngredient(food: food ?? this.food, grams: grams ?? this.grams);
}
