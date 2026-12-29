import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/theme.dart';
import '../../../core/body/domain/body_entry_entity.dart';
import '../../../core/body/state/body_provider.dart';
import '../../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../../core/nutrition/state/daily_log_provider.dart';
import '../../../core/sessions/domain/session_entity.dart';
import '../../../core/sessions/state/session_history_provider.dart';
import '../../../core/settings/state/settings_provider.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../../utils/extensions/num_ext.dart';
import '../../common/widgets/widgets.dart';

/// Weight change between the last weigh-in before [from] and the last one up to [to].
double? weightChange(List<BodyEntry> body, DateTime from, DateTime to) {
  double? before, firstInRange, last;
  for (final b in body) {
    if (b.weight == null || b.day.isAfter(to)) continue;
    if (b.day.isBefore(from)) {
      before = b.weight;
    } else {
      firstInRange ??= b.weight;
    }
    last = b.weight;
  }
  final start = before ?? firstInRange;
  if (last == null || start == null || (before == null && firstInRange == last)) return null;
  return last - start;
}

int doneCount(List<Session> sessions) => sessions.where((s) => !s.isRunning).length;

/// Week: average kcal as the main number, one column per day split by meal.
class WeekView extends ConsumerWidget {
  const WeekView({super.key, required this.anchor, required this.onOpenDay});
  final DateTime anchor;
  final ValueChanged<DateTime> onOpenDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final u = ref.watch(unitsProvider);
    final from = anchor.weekStart, to = from.addDays(6);
    final summaries = ref.watch(summariesProvider((from, to)));
    final sessions = ref.watch(sessionsInRangeProvider((from, to.addDays(1)))).value ?? const <Session>[];
    final body = ref.watch(bodyEntriesProvider).value ?? const [];
    final goal = summaries.first.goal;
    final logged = summaries.where((s) => s.entries.isNotEmpty).toList();
    final avg = logged.map((s) => s.eaten.kcal).average;
    final avgProtein = logged.map((s) => s.eaten.protein).average;
    final change = weightChange(body, from, to);
    final today = Days.today;

    final cols = [
      for (final s in summaries)
        WeekColumn(
          label: DateFmt.weekdayLetters[s.day.weekday - 1],
          isToday: s.day.isSameDay(today),
          parts: [
            s.mealTotal(Meal.breakfast).kcal,
            s.mealTotal(Meal.lunch).kcal,
            s.mealTotal(Meal.dinner).kcal + s.mealTotal(Meal.snack).kcal,
          ],
          workout: sessions.any((x) => x.startedAt.isSameDay(s.day) && !x.isRunning)
              ? WorkoutMark.done
              : WorkoutMark.none,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HeroNumber(avg == null ? '–' : u.fmtEnergy(avg)),
        HeroLabel([l10n.averagePerDay(u.e)], right: [if (goal != null) l10n.targetValue(u.fmtEnergy(goal.kcal))]),
        WeekColumns(columns: cols, target: goal?.kcal, onTap: (i) => onOpenDay(summaries[i].day)),
        ChartLegend([
          (ChartLegend.square(c.accent), l10n.legendBreakfast),
          (ChartLegend.square(c.accent, opacity: 0.6), l10n.legendLunch),
          (ChartLegend.square(c.accent, opacity: 0.3), l10n.legendDinnerSnacks),
          (Text('·', style: TextStyle(color: c.text, fontSize: 11)), l10n.workoutInline),
        ]),
        const SizedBox(height: 30),
        StatsRow([
          ('${doneCount(sessions)}', l10n.workoutsInline(doneCount(sessions))),
          (avgProtein == null ? '–' : l10n.gramsValue('${avgProtein.round()}'), l10n.avgProtein),
          (change == null ? '–' : u.weightOut(change).signed(1), l10n.unitThisWeek(u.w)),
        ]),
      ],
    );
  }
}
