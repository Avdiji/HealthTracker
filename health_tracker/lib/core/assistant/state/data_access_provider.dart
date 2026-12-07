import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/assistant_repo_impl.dart';
import '../domain/data_access_policy_entity.dart';

final dataAccessPolicyProvider = StreamProvider<DataAccessPolicy>(
  (ref) => ref.watch(assistantRepoProvider).watchPolicy(),
);

final class DataAccessActions {
  const DataAccessActions(this._ref);
  final Ref _ref;

  Future<void> toggle(DataCategory c) async {
    final repo = _ref.read(assistantRepoProvider);
    await repo.savePolicy((await repo.getPolicy()).toggle(c));
  }

  Future<void> setProposals(bool v) async {
    final repo = _ref.read(assistantRepoProvider);
    await repo.savePolicy((await repo.getPolicy()).withProposals(v));
  }
}

final dataAccessActionsProvider = Provider((ref) => DataAccessActions(ref));
