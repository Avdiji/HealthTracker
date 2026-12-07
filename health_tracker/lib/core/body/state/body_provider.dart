import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/body_repo_impl.dart';
import '../domain/body_entry_entity.dart';
import '../domain/body_usecases.dart';

/// All body entries, oldest first.
final bodyEntriesProvider = StreamProvider<List<BodyEntry>>((ref) => ref.watch(bodyRepoProvider).watchAll());

final latestWeightProvider = Provider<double?>((ref) {
  final all = ref.watch(bodyEntriesProvider).value ?? const [];
  for (final e in all.reversed) {
    if (e.weight != null) return e.weight;
  }
  return null;
});

final logBodyEntryProvider = Provider((ref) => LogBodyEntryUseCase(ref.watch(bodyRepoProvider)));
final deleteBodyEntryProvider = Provider((ref) => DeleteBodyEntryUseCase(ref.watch(bodyRepoProvider)));
