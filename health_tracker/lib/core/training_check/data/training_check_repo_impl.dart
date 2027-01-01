import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/db/kv_store.dart';
import '../domain/training_check_entity.dart';
import '../domain/training_check_repo.dart';

final class TrainingCheckRepoImpl implements TrainingCheckRepo {
  const TrainingCheckRepoImpl(this._kv);
  final KvStore _kv;

  static TrainingCheck _read(Map<String, dynamic>? j) => j == null ? const TrainingCheck() : TrainingCheck.fromJson(j);

  @override
  Stream<TrainingCheck> watch() => _kv.watch(KvKeys.trainingCheck).map(_read);

  @override
  Future<TrainingCheck> get() async => _read(await _kv.read(KvKeys.trainingCheck));

  @override
  Future<void> setAuto(bool auto) async =>
      _kv.write(KvKeys.trainingCheck, TrainingCheck(auto: auto, lastRunAt: (await get()).lastRunAt).toJson());

  @override
  Future<void> markRun(DateTime at) async =>
      _kv.write(KvKeys.trainingCheck, TrainingCheck(auto: (await get()).auto, lastRunAt: at).toJson());
}

final trainingCheckRepoProvider = Provider<TrainingCheckRepo>(
  (ref) => TrainingCheckRepoImpl(ref.watch(kvStoreProvider)),
);
