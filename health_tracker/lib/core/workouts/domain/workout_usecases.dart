import '../../../utils/exceptions/app_exception.dart';
import 'workout_entity.dart';
import 'workout_repo.dart';

final class SaveWorkoutUseCase {
  const SaveWorkoutUseCase(this._repo);
  final WorkoutRepo _repo;

  Future<int> call(Workout w) {
    if (w.name.trim().isEmpty) {
      throw const ValidationException('A workout needs a name.', code: ErrorCode.workoutNameMissing);
    }
    return _repo.save(w.copyWith(name: w.name.trim()));
  }
}

final class DuplicateWorkoutUseCase {
  const DuplicateWorkoutUseCase(this._repo);
  final WorkoutRepo _repo;

  Future<int> call(Workout w, {required String name}) =>
      _repo.save(Workout(name: name, notes: w.notes, exercises: w.exercises));
}

final class DeleteWorkoutUseCase {
  const DeleteWorkoutUseCase(this._repo);
  final WorkoutRepo _repo;

  Future<void> call(int id) => _repo.delete(id);
}
