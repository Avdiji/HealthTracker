import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../utils/extensions/date_ext.dart';
import '../../body/state/body_provider.dart';
import '../../dishes/data/dish_repo_impl.dart';
import '../../foods/data/food_repo_impl.dart';
import '../../sessions/state/session_history_provider.dart';
import '../../settings/state/profile_provider.dart';
import '../data/nutrition_repo_impl.dart';
import '../domain/daily_summary_entity.dart';
import '../domain/food_log_entry_entity.dart';
import '../domain/nutrition_usecases.dart';
import 'nutrition_goal_provider.dart';

/// Food log entries of the inclusive day range.
final foodLogRangeProvider = StreamProvider.family<List<FoodLogEntry>, (DateTime, DateTime)>(
  (ref, r) => ref.watch(nutritionRepoProvider).watchRange(r.$1, r.$2),
);

final activitiesRangeProvider = StreamProvider.family<List<ActivityEntry>, (DateTime, DateTime)>(
  (ref, r) => ref.watch(nutritionRepoProvider).watchActivities(r.$1, r.$2),
);

/// Daily summaries (eaten, targets, energy out) for every day of the inclusive range.
final summariesProvider = Provider.family<List<DailySummary>, (DateTime, DateTime)>((ref, r) {
  final from = r.$1.dateOnly, to = r.$2.dateOnly;
  return const BuildDailySummariesUseCase()(
    days: Days.range(from, to),
    entries: ref.watch(foodLogRangeProvider((from, to))).value ?? const [],
    goal: ref.watch(nutritionGoalProvider).value,
    profile: ref.watch(profileProvider).value,
    body: ref.watch(bodyEntriesProvider).value ?? const [],
    sessions: ref.watch(sessionsInRangeProvider((from, to.addDays(1)))).value ?? const [],
    activities: ref.watch(activitiesRangeProvider((from, to))).value ?? const [],
  );
});

final daySummaryProvider = Provider.family<DailySummary, DateTime>((ref, day) {
  final d = day.dateOnly;
  return ref.watch(summariesProvider((d, d))).first;
});

final logFoodProvider = Provider(
  (ref) => LogFoodUseCase(ref.watch(nutritionRepoProvider), ref.watch(foodRepoProvider)),
);
final logDishProvider = Provider(
  (ref) => LogDishUseCase(ref.watch(nutritionRepoProvider), ref.watch(dishRepoProvider)),
);
final quickAddProvider = Provider((ref) => QuickAddUseCase(ref.watch(nutritionRepoProvider)));
final updateLogEntryProvider = Provider((ref) => UpdateLogEntryUseCase(ref.watch(nutritionRepoProvider)));
final deleteLogEntryProvider = Provider((ref) => DeleteLogEntryUseCase(ref.watch(nutritionRepoProvider)));
final addActivityProvider = Provider((ref) => AddActivityUseCase(ref.watch(nutritionRepoProvider)));
final nutritionDeleteActivity = Provider((ref) => ref.watch(nutritionRepoProvider).deleteActivity);
