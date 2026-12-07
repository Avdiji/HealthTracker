import '../../../utils/exceptions/app_exception.dart';
import 'food_entity.dart';
import 'food_repo.dart';

final class SaveFoodUseCase {
  const SaveFoodUseCase(this._repo);
  final FoodRepo _repo;

  Future<int> call(Food food) {
    if (food.name.trim().isEmpty) throw const ValidationException('A food needs a name.');
    if (food.kcal100 < 0 || food.protein100 < 0 || food.carbs100 < 0 || food.fat100 < 0) {
      throw const ValidationException('Values can not be negative.');
    }
    return _repo.save(food.copyWith(name: food.name.trim()));
  }
}

final class DeleteFoodUseCase {
  const DeleteFoodUseCase(this._repo);
  final FoodRepo _repo;

  Future<void> call(int id) => _repo.delete(id);
}

final class SearchFoodsUseCase {
  const SearchFoodsUseCase(this._repo);
  final FoodRepo _repo;

  Future<List<Food>> call(String query, {int limit = 50}) =>
      query.trim().isEmpty ? _repo.recent(limit: limit) : _repo.search(query.trim(), limit: limit);
}
