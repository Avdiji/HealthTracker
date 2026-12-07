import 'exercise_entity.dart';

abstract interface class ExerciseRepo {
  Stream<List<Exercise>> watchAll();
  Future<List<Exercise>> getAll();
  Future<Exercise?> byId(int id);
  Future<Exercise?> byName(String name);
  Future<int> save(Exercise exercise);
  Future<void> delete(int id);
  Future<int> count();
}
