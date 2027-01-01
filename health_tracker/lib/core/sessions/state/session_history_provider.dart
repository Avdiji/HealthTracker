import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../utils/extensions/date_ext.dart';
import '../../settings/state/profile_provider.dart';
import '../data/session_repo_impl.dart';
import '../domain/session_entity.dart';
import '../domain/session_usecases.dart';

/// Sessions with `startedAt` in [from, to), newest first.
final sessionsInRangeProvider = StreamProvider.family<List<Session>, (DateTime, DateTime)>(
  (ref, r) => ref.watch(sessionRepoProvider).watchRange(r.$1, r.$2),
);

/// Sessions of the last 13 months (enough for history, week and month views).
final recentSessionsProvider = StreamProvider<List<Session>>((ref) {
  final today = Days.today;
  return ref.watch(sessionRepoProvider).watchRange(DateTime(today.year - 1, today.month - 1), today.addDays(1));
});

/// When each saved workout was last done, by workout id (within [recentSessionsProvider]).
final workoutLastDoneProvider = Provider<Map<int, DateTime>>((ref) {
  final out = <int, DateTime>{};
  for (final s in ref.watch(recentSessionsProvider).value ?? const <Session>[]) {
    if (s.workoutId != null && !s.isRunning) out.putIfAbsent(s.workoutId!, () => s.startedAt);
  }
  return out;
});

final sessionByIdProvider = StreamProvider.family<Session?, int>(
  (ref, id) => ref.watch(sessionRepoProvider).watchById(id),
);

final updateSessionProvider = Provider((ref) => UpdateSessionUseCase(ref.watch(sessionRepoProvider)));
final deleteSessionProvider = Provider((ref) => DeleteSessionUseCase(ref.watch(sessionRepoProvider)));
final estimateKcalProvider = Provider((ref) => const EstimateSessionKcalUseCase());
final draftLogProvider = Provider((ref) => DraftLogUseCase(ref.watch(sessionRepoProvider)));
final saveLogProvider = Provider(
  (ref) => SaveLogUseCase(ref.watch(sessionRepoProvider), ref.watch(estimateKcalProvider)),
);

/// Re-estimates the burn of a finished session from the current profile.
final reestimateKcalProvider = Provider((ref) {
  final est = ref.watch(estimateKcalProvider);
  final bmr = ref.watch(currentBmrProvider);
  return (Session s) => est(s, bmr: bmr).roundToDouble();
});
