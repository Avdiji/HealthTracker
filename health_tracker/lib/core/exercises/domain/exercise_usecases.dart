import '../../../utils/exceptions/app_exception.dart';
import 'exercise_entity.dart';
import 'exercise_repo.dart';

final class SaveExerciseUseCase {
  const SaveExerciseUseCase(this._repo);
  final ExerciseRepo _repo;

  Future<int> call(Exercise e) async {
    final name = e.name.trim();
    if (name.isEmpty) {
      throw const ValidationException('An exercise needs a name.', code: ErrorCode.exerciseNameMissing);
    }
    final existing = await _repo.byName(name);
    if (existing != null && existing.id != e.id) {
      throw ValidationException('"$name" already exists.', code: ErrorCode.exerciseExists, args: [name]);
    }
    return _repo.save(e.copyWith(name: name));
  }
}

final class DeleteExerciseUseCase {
  const DeleteExerciseUseCase(this._repo);
  final ExerciseRepo _repo;

  Future<void> call(int id) => _repo.delete(id);
}

/// Finds an exercise by name or creates it. Used by imports and approved proposals.
final class ResolveExerciseUseCase {
  const ResolveExerciseUseCase(this._repo);
  final ExerciseRepo _repo;

  Future<int> call(Exercise e) async => (await _repo.byName(e.name))?.id ?? await _repo.save(e);
}
