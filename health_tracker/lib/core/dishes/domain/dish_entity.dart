import '../../foods/domain/food_entity.dart';
import 'dish_ingredient_entity.dart';

/// A saved dish: foods plus grams, with a servings count (F-DI-01).
final class Dish {
  const Dish({
    this.id,
    required this.name,
    this.servings = 1,
    this.favorite = false,
    this.notes = '',
    this.ingredients = const [],
    this.source = 'manual',
  });

  final int? id;
  final String name;
  final double servings;
  final bool favorite;
  final String notes;
  final List<DishIngredient> ingredients;
  final String source;

  double get totalGrams => ingredients.fold(0, (a, i) => a + i.grams);
  Macros get total => Macros.sumOf(ingredients.map((i) => i.macros));
  Macros get perServing => servings <= 0 ? total : total.scale(1 / servings);
  Macros get per100 => totalGrams <= 0 ? Macros.zero : total.scale(100 / totalGrams);
  double get gramsPerServing => servings <= 0 ? totalGrams : totalGrams / servings;

  Dish copyWith({
    int? id,
    String? name,
    double? servings,
    bool? favorite,
    String? notes,
    List<DishIngredient>? ingredients,
  }) => Dish(
    id: id ?? this.id,
    name: name ?? this.name,
    servings: servings ?? this.servings,
    favorite: favorite ?? this.favorite,
    notes: notes ?? this.notes,
    ingredients: ingredients ?? this.ingredients,
    source: source,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'servings': servings,
    'per_serving': perServing.toJson(),
    'ingredients': [
      for (final i in ingredients) {'food_id': i.food.id, 'name': i.food.name, 'grams': i.grams},
    ],
  };
}
