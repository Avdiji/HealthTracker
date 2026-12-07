import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/theme.dart';
import '../../../core/body/state/body_provider.dart';
import '../../../core/nutrition/domain/daily_summary_entity.dart';
import '../../../core/nutrition/state/daily_log_provider.dart';
import '../../../core/plans/state/active_plan_provider.dart';
import '../../../core/sessions/domain/session_entity.dart';
import '../../../core/sessions/state/session_history_provider.dart';
import '../../../core/settings/state/settings_provider.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../../utils/extensions/num_ext.dart';
import '../../common/widgets/widgets.dart';
import 'week_view.dart';

/// Month: weight change as the main number, then a heat map with one row per week.
class MonthView extends ConsumerWidget {
  const MonthView({super.key, required this.anchor, required this.onOpenDay});
  final DateTime anchor;
  final ValueChanged<DateTime> onOpenDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final u = ref.watch(unitsProvider);
    final first = anchor.monthStart;
    final last = DateTime(first.year, first.month, first.daysInMonth);
    final today = Days.today;
    final summaries = ref.watch(summariesProvider((first, last)));
    final sessions = ref.watch(sessionsInRangeProvider((first, last.addDays(1)))).value ?? const <Session>[];
    final plan = ref.watch(activePlanProvider).value;
    final body = ref.watch(bodyEntriesProvider).value ?? const [];
    final change = weightChange(body, first, last);
    double? latest;
    for (final b in body) {
      if (b.weight != null && !b.day.isAfter(last)) latest = b.weight;
    }

    // Week rows, Monday-based.
    final rows = <HeatRow>[];
    for (var start = first.weekStart; !start.isAfter(last); start = start.addDays(7)) {
      final end = start.addDays(6);
      final cells = <HeatCell>[];
      for (var i = 0; i < 7; i++) {
        final d = start.addDays(i);
        if (d.month != first.month) {
          cells.add(const HeatCell(HeatStatus.outside));
          continue;
        }
        final s = summaries[d.day - 1];
        final worked = sessions.any((x) => x.startedAt.isSameDay(d) && !x.isRunning);
        final planned = plan != null && plan.daysOn(d).isNotEmpty;
        final status = d.isAfter(today)
            ? HeatStatus.future
            : d.isSameDay(today) && s.entries.isEmpty
            ? HeatStatus.today
            : switch (s.status) {
                DayStatus.empty => d.isSameDay(today) ? HeatStatus.today : HeatStatus.empty,
                DayStatus.under => HeatStatus.under,
                DayStatus.onTarget => HeatStatus.onTarget,
                DayStatus.over => HeatStatus.over,
              };
        cells.add(HeatCell(status, workout: worked, planned: planned, day: d));
      }
      final inMonth = Days.range(start.isBefore(first) ? first : start, end.isAfter(last) ? last : end);
      final weekSessions = sessions.where((x) => inMonth.any((d) => x.startedAt.isSameDay(d))).toList();
      final logged = inMonth.map((d) => summaries[d.day - 1]).where((s) => s.entries.isNotEmpty).toList();
      final avg = logged.map((s) => s.eaten.kcal).average;
      rows.add(
        HeatRow(
          label: '${inMonth.first.day} – ${inMonth.last.day}',
          cells: cells,
          value:
              '${doneCount(weekSessions)}/${math.max(plannedCount(plan, inMonth.first, inMonth.last), doneCount(weekSessions))}',
          sub: '${avg == null ? '—' : u.fmtEnergy(avg)} ${u.e}',
        ),
      );
    }

    final logged = summaries.where((s) => s.entries.isNotEmpty && !s.day.isAfter(today)).toList();
    final onTarget = logged.where((s) => s.status == DayStatus.onTarget).length;
    final avgProtein = logged.map((s) => s.eaten.protein).average;
    final done = doneCount(sessions);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HeroNumber(change == null ? '–' : u.weightOut(change).signed(1)),
        HeroLabel(
          ['${u.w} since ${DateFmt.dayMonth(first)}'],
          right: [if (latest != null) '${u.fmtWeight(latest)} ${u.w} now'],
        ),
        MonthHeat(rows: rows, onTapDay: (d) => d.isAfter(today) ? null : onOpenDay(d)),
        ChartLegend([
          (ChartLegend.square(c.accent), 'on target'),
          (ChartLegend.square(c.amber), 'over'),
          (ChartLegend.square(c.under), 'under'),
          (Text('•', style: TextStyle(color: c.text, fontSize: 11)), 'workout'),
        ]),
        const SizedBox(height: 30),
        StatsRow([
          ('$done/${math.max(plannedCount(plan, first, last), done)}', 'workouts'),
          ('$onTarget/${logged.length}', 'days on target'),
          (avgProtein == null ? '–' : '${avgProtein.round()} g', 'avg protein'),
        ]),
      ],
    );
  }
}
