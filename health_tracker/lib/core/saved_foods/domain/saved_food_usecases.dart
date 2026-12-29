import '../../../utils/exceptions/app_exception.dart';
import 'saved_food_entity.dart';
import 'saved_food_repo.dart';

final class SaveSavedFoodUseCase {
  const SaveSavedFoodUseCase(this._repo);
  final SavedFoodRepo _repo;

  Future<int> call(SavedFood item) {
    if (item.name.trim().isEmpty) {
      throw const ValidationException('Give it a name.', code: ErrorCode.nameMissing);
    }
    if (item.macros.isNegative) {
      throw const ValidationException('Values can not be negative.', code: ErrorCode.negativeValues);
    }
    if (item.grams != null && item.grams! <= 0) {
      throw const ValidationException('Enter an amount above 0 g.', code: ErrorCode.gramsNotPositive);
    }
    return _repo.save(item.copyWith(name: item.name.trim(), note: item.note.trim()));
  }
}

final class DeleteSavedFoodUseCase {
  const DeleteSavedFoodUseCase(this._repo);
  final SavedFoodRepo _repo;

  Future<void> call(int id) => _repo.delete(id);
}
