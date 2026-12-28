import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/routes.dart';
import '../../../core/exercises/domain/exercise_entity.dart';
import '../../../core/exercises/state/exercise_provider.dart';
import '../../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../../core/nutrition/state/daily_log_provider.dart';
import '../../../core/progress/domain/progress_usecases.dart';
import '../../../core/sessions/domain/session_entity.dart';
import '../../../core/sessions/state/session_history_provider.dart';
import '../../../core/settings/state/settings_provider.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../../utils/extensions/iterable_ext.dart';
import '../../common/widgets/widgets.dart';
import '../../session/session_summary_screen.dart';
import '../activity_sheet.dart';

/// Train → History: the last four weeks as one number, sets per week as bars, then a timeline per month with
/// every logged workout and manual activity (F-WO-05, F-NU-04).
class HistoryView extends ConsumerWidget {
  const HistoryView({super.key});

  static const _weeks = 8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = Days.today;
    final sessions = (ref.watch(recentSessionsProvider).value ?? const <Session>[]).where((s) => !s.isRunning).toList();
    final activities =
        ref.watch(activitiesRangeProvider((DateTime(today.year - 1, today.month - 1), today))).value ??
        const <ActivityEntry>[];
    if (sessions.isEmpty && activities.isEmpty) {
      return const EmptyState('Nothing logged yet. Start a workout or add an activity.', top: 40);
    }
    final categories = {for (final e in ref.watch(exercisesProvider).value ?? const <Exercise>[]) e.id!: e.category};
    final events = [
      for (final s in sessions) (at: s.startedAt, row: _workout(context, ref, s, categories)),
      // Activities have a day but no time: they follow that day's workouts.
      for (final a in activities) (at: a.day.dateOnly, row: _activity(context, ref, a)),
    ]..sort((a, b) => b.at.compareTo(a.at));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (sessions.isNotEmpty) ..._overview(sessions, today),
        for (final MapEntry(key: month, value: list) in events.groupBy((e) => e.at.monthStart).entries) ...[
          SectionLabel(
            month.year == today.year ? DateFmt.month(month) : '${DateFmt.month(month)} ${month.year}',
            top: 30,
          ),
          CalmTimeline(top: 2, children: [for (final e in list) e.row]),
        ],
      ],
    );
  }

  List<Widget> _overview(List<Session> sessions, DateTime today) {
    int count(int fromDaysAgo, int toDaysAgo) => sessions
        .where(
          (s) =>
              !s.startedAt.isBefore(today.addDays(-fromDaysAgo)) && s.startedAt.isBefore(today.addDays(1 - toDaysAgo)),
        )
        .length;
    final now = count(27, 0);
    final diff = now - count(55, 28);
    return [
      HeroNumber('$now', unit: now == 1 ? 'workout' : 'workouts', top: 30),
      HeroLabel(
        const ['last 4 weeks'],
        right: [diff == 0 ? 'same as before' : '${diff > 0 ? '+$diff' : '−${-diff}'} vs. the 4 before'],
      ),
      WeekBars(
        weeklySets(sessions, today, weeks: _weeks),
        firstLabel: DateFmt.dayMonth(today.addDays(-7 * (_weeks - 1))),
      ),
    ];
  }

  String _day(DateTime d) => d.isToday ? 'Today' : DateFmt.dayLong(d);

  Widget _workout(BuildContext context, WidgetRef ref, Session s, Map<int, ExerciseCategory> categories) {
    final u = ref.watch(unitsProvider);
    return TimelineEvent(
      kind: EventKind.done,
      time: '${_day(s.startedAt)} · ${DateFmt.time(s.startedAt)}',
      title: s.name,
      trailingWidget: s.prCount == 0
          ? null
          : Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Tag('${s.prCount} PR', tone: TagTone.amber),
            ),
      trailing: s.kcalBurned == null ? null : u.energyWithUnit(s.kcalBurned!),
      onTap: () => Routes.push(context, SessionSummaryScreen(id: s.id!)),
      child: CategorySplit(
        s.setsByCategory(categories),
        top: 8,
        note: s.volume > 0 ? '${u.fmtWeight(s.volume)} ${u.w}' : null,
      ),
    );
  }

  Widget _activity(BuildContext context, WidgetRef ref, ActivityEntry a) => TimelineEvent(
    kind: EventKind.now,
    time: '${_day(a.day)} · Activity',
    title: a.name,
    trailing: ref.watch(unitsProvider).energyWithUnit(a.kcal),
    onTap: () => showActivitySheet(context, day: a.day),
  );
}
