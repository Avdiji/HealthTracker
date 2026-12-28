import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../utils/extensions/date_ext.dart';
import '../../sessions/data/session_repo_impl.dart';
import '../../sessions/state/session_history_provider.dart';
import '../domain/personal_record_entity.dart';
import '../domain/progress_point_entity.dart';
import '../domain/progress_usecases.dart';

final exerciseProgressProvider = FutureProvider.autoDispose
    .family<ExerciseProgress, (int, ProgressMetric, ProgressRange)>((ref, a) {
      ref.watch(recentSessionsProvider); // recompute after new sets
      return GetExerciseProgressUseCase(ref.watch(sessionRepoProvider))(a.$1, a.$2, from: a.$3.from(DateTime.now()));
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
