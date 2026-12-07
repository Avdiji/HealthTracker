import 'workout_entity.dart';

abstract interface class WorkoutRepo {
  Stream<List<Workout>> watchAll();
  Future<List<Workout>> getAll();
  Future<Workout?> byId(int id);
  Future<Workout?> byName(String name);
  Future<int> save(Workout workout);
  Future<void> delete(int id);
}
