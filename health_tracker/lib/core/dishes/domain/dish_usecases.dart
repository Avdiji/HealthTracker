import '../../../utils/exceptions/app_exception.dart';
import 'dish_entity.dart';
import 'dish_repo.dart';

final class SaveDishUseCase {
  const SaveDishUseCase(this._repo);
  final DishRepo _repo;

  Future<int> call(Dish dish) {
    if (dish.name.trim().isEmpty) throw const ValidationException('A dish needs a name.');
    if (dish.servings <= 0) throw const ValidationException('Servings must be more than 0.');
    return _repo.save(dish.copyWith(name: dish.name.trim()));
  }
}

final class DuplicateDishUseCase {
  const DuplicateDishUseCase(this._repo);
  final DishRepo _repo;

  Future<int> call(Dish dish) => _repo.save(
    Dish(name: '${dish.name} (copy)', servings: dish.servings, notes: dish.notes, ingredients: dish.ingredients),
  );
}

final class DeleteDishUseCase {
  const DeleteDishUseCase(this._repo);
  final DishRepo _repo;

  Future<void> call(int id) => _repo.delete(id);
}
