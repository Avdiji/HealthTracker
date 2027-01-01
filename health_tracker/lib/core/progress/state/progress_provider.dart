import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../utils/extensions/date_ext.dart';
import '../../sessions/data/session_repo_impl.dart';
import '../../sessions/domain/session_repo.dart';
import '../../sessions/state/session_history_provider.dart';
import '../domain/personal_record_entity.dart';
import '../domain/progress_point_entity.dart';
import '../domain/progress_usecases.dart';

/// Every set of one exercise, oldest first. Chart and statistics derive from it, so another range needs no loading.
final exerciseSetsProvider = FutureProvider.autoDispose.family<List<DatedSet>, int>((ref, id) {
  ref.watch(recentSessionsProvider); // again after new sets
  return ref.watch(sessionRepoProvider).setsForExercise(id);
});

final exerciseTrendsProvider = FutureProvider.autoDispose.family<List<ExerciseTrend>, ProgressRange>((ref, r) {
  ref.watch(recentSessionsProvider);
  return GetExerciseTrendsUseCase(ref.watch(sessionRepoProvider))(
    r.from(DateTime.now()) ?? DateTime(2000),
    Days.today.addDays(1),
  );
});

/// Short trend per exercise id for the exercise library.
final exerciseSeriesProvider = Provider<Map<int, List<double>>>(
  (ref) => exerciseSeries(ref.watch(recentSessionsProvider).value ?? const []),
);

final personalRecordsProvider = FutureProvider.autoDispose<List<PersonalRecord>>((ref) {
  ref.watch(recentSessionsProvider);
  return GetPersonalRecordsUseCase(ref.watch(sessionRepoProvider))(DateTime(2000), Days.today.addDays(1));
});
