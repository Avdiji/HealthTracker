import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sessions/data/session_repo_impl.dart';
import '../../sessions/domain/set_log_entity.dart';
import '../../sessions/state/session_history_provider.dart';
import '../data/exercise_repo_impl.dart';
import '../domain/exercise_entity.dart';
import '../domain/exercise_usecases.dart';

final exercisesProvider = StreamProvider<List<Exercise>>((ref) => ref.watch(exerciseRepoProvider).watchAll());

/// Best set per exercise id (library shows it on the right).
final bestSetsProvider = FutureProvider<Map<int, SetLog>>((ref) {
  ref.watch(exercisesProvider);
  ref.watch(recentSessionsProvider); // recompute after new or deleted sets
  return ref.watch(sessionRepoProvider).bestSets();
});

final saveExerciseProvider = Provider((ref) => SaveExerciseUseCase(ref.watch(exerciseRepoProvider)));
final deleteExerciseProvider = Provider((ref) => DeleteExerciseUseCase(ref.watch(exerciseRepoProvider)));
