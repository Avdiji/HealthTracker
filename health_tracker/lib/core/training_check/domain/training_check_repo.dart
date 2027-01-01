import 'training_check_entity.dart';

abstract interface class TrainingCheckRepo {
  Stream<TrainingCheck> watch();
  Future<TrainingCheck> get();
  Future<void> setAuto(bool auto);
  Future<void> markRun(DateTime at);
}
