import '../../../config/constants.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../progress/domain/progress_point_entity.dart';
import 'daily_summary_entity.dart';
import 'food_log_entry_entity.dart';
import 'nutrition_goal_entity.dart';

enum FoodMetric {
  energy,
  protein,
  carbs,
  fat;

  double of(Macros m) => switch (this) {
    energy => m.kcal,
    protein => m.protein,
    carbs => m.carbs,
    fat => m.fat,
  };

  double? target(NutritionGoal? g) => switch (this) {
    energy => g?.kcal,
    protein => g?.protein,
    carbs => g?.carbs,
    fat => null,
  };

  /// The same limits as in the month overview, but protein just has to be reached.
  DayStatus status(double value, double target) {
    if (value < target * (1 - AppConstants.onTargetTolerance)) return DayStatus.under;
    if (this != protein && value > target * (1 + AppConstants.onTargetTolerance)) return DayStatus.over;
    return DayStatus.onTarget;
  }
}

/// One bar: a day, a week or a month (inclusive). [average] is per logged day, null without any.
typedef FoodBucket = ({DateTime from, DateTime to, double? average});

/// What a food added up to in the range.
typedef FoodShare = ({String name, int times, double total});

/// Statistics of one [metric] over a range (Food tab, F-NU-11). Only days with entries count, so a day nobody logged
/// doesn't look like fasting.
final class FoodStats {
  FoodStats._(this.metric, this.days, this.buckets, this._entries);

  factory FoodStats(
    FoodMetric metric,
    Iterable<FoodLogEntry> entries, {
    required ProgressRange range,
    required DateTime today,
  }) {
    final starts = bucketStarts(range, today);
    final used = [
      for (final e in entries)
        if (!e.day.isBefore(starts.first) && !e.day.isAfter(today)) e,
    ];
    final days = <DateTime, double>{};
    for (final e in used) {
      days.update(e.day.dateOnly, (v) => v + metric.of(e.macros), ifAbsent: () => metric.of(e.macros));
    }
    return FoodStats._(metric, days, [
      for (final (i, from) in starts.indexed)
        () {
          final to = i + 1 < starts.length ? starts[i + 1].addDays(-1) : today;
          final v = [
            for (final d in days.entries)
              if (!d.key.isBefore(from) && !d.key.isAfter(to)) d.value,
          ];
          return (from: from, to: to, average: v.isEmpty ? null : v.reduce((a, b) => a + b) / v.length);
        }(),
    ], used);
  }

  final FoodMetric metric;

  /// Total per logged day.
  final Map<DateTime, double> days;
  final List<FoodBucket> buckets;
  final List<FoodLogEntry> _entries;

  /// Days for a week and a month, calendar weeks for three months, calendar months for longer.
  static List<DateTime> bucketStarts(ProgressRange range, DateTime today) => switch (range) {
    ProgressRange.w1 || ProgressRange.m1 => [for (var i = range.days! - 1; i >= 0; i--) today.addDays(-i)],
    ProgressRange.m3 => [for (var i = 12; i >= 0; i--) today.weekStart.addDays(-7 * i)],
    _ => [for (var i = 11; i >= 0; i--) DateTime(today.year, today.month - i)],
  };

  double get total => days.values.fold(0, (a, b) => a + b);
  double? get average => days.isEmpty ? null : total / days.length;
  double? get lowest => days.isEmpty ? null : days.values.reduce((a, b) => a < b ? a : b);
  double? get highest => days.isEmpty ? null : days.values.reduce((a, b) => a > b ? a : b);

  int daysOnTarget(double target) => days.values.where((v) => metric.status(v, target) == DayStatus.onTarget).length;

  /// Average of a meal per logged day.
  double mealAverage(Meal meal) => days.isEmpty
      ? 0
      : _entries.where((e) => e.meal == meal).fold<double>(0, (a, e) => a + metric.of(e.macros)) / days.length;

  /// The foods with the most of it, grouped by name.
  List<FoodShare> top(int count) {
    final byName = <String, FoodShare>{};
    for (final e in _entries) {
      final old = byName[e.name.trim().toLowerCase()];
      byName[e.name.trim().toLowerCase()] = (
        name: old?.name ?? e.name.trim(),
        times: (old?.times ?? 0) + 1,
        total: (old?.total ?? 0) + metric.of(e.macros),
      );
    }
    final list = byName.values.where((f) => f.total > 0).toList()..sort((a, b) => b.total.compareTo(a.total));
    return list.take(count).toList();
  }
}
