import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/routes.dart';
import '../../../config/theme.dart';
import '../../../core/exercises/domain/exercise_entity.dart';
import '../../../core/exercises/state/exercise_provider.dart';
import '../../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../../core/nutrition/state/daily_log_provider.dart';
import '../../../core/progress/domain/training_week_entity.dart';
import '../../../core/sessions/domain/session_entity.dart';
import '../../../core/sessions/state/session_history_provider.dart';
import '../../../core/settings/state/settings_provider.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../../utils/extensions/num_ext.dart';
import '../../../utils/formatters/units.dart';
import '../../common/widgets/widgets.dart';
import '../../session/log_editor_screen.dart';
import '../../session/session_summary_screen.dart';
import '../activity_sheet.dart';
import 'training_chart.dart';

/// Train → History: twelve weeks as one chart, a different type per metric (sets as a rose and volume as lines by
/// muscle category, burned kcal as a calendar).
/// Selecting a week shows its total and lists its workouts and activities (F-WO-05, F-NU-04).
class HistoryView extends ConsumerStatefulWidget {
  const HistoryView({super.key});

  @override
  ConsumerState<HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends ConsumerState<HistoryView> {
  static const _count = 12;

  TrainingMetric _metric = TrainingMetric.sets;

  /// Pages of [_count] weeks back from today.
  int _page = 0;

  /// Monday of the tapped week; null picks the latest week with something in it.
  DateTime? _monday;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final u = ref.watch(unitsProvider);
    final today = Days.today;
    // Both providers go back to the same day.
    final start = DateTime(today.year - 1, today.month - 1);
    final sessions = (ref.watch(recentSessionsProvider).value ?? const <Session>[]).where((s) => !s.isRunning);
    final activities = ref.watch(activitiesRangeProvider((start, today))).value ?? const <ActivityEntry>[];
    if (sessions.isEmpty && activities.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EmptyState(l10n.historyEmpty, top: 40),
          ActionBar(top: 30, [ActionBarItem('＋', l10n.logWorkout, () => logWorkout(context, ref, day: today))]),
        ],
      );
    }
    final categories = {for (final e in ref.watch(exercisesProvider).value ?? const <Exercise>[]) e.id!: e.category};

    // One extra week in front, to compare the first column with.
    final all = trainingWeeks(sessions, activities, until: today.addDays(-7 * _count * _page), count: _count + 1);
    final weeks = all.sublist(1);
    final splits = [for (final w in weeks) w.split(_metric, categories)];
    var i = weeks.indexWhere((w) => w.monday == _monday);
    if (i < 0) i = weeks.lastIndexWhere((w) => w.sessions.isNotEmpty);
    if (i < 0) i = weeks.lastIndexWhere((w) => !w.isEmpty);
    if (i < 0) i = weeks.length - 1;
    final week = weeks[i];
    final value = week.total(_metric);
    final diff = value - all[i].total(_metric);
    final shown = {for (final s in splits) ...s.map((p) => p.$1)};
    final ofWeek = {for (final (k, v) in splits[i]) k: v};
    void select(int x) => setState(() => _monday = weeks[x].monday);
    String format(double v) => _fmt(u, v);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HeroNumber(_fmt(u, value), unit: _unit(u, value), top: 30),
        HeroLabel(
          [_weekLabel(week, today)],
          right: [
            diff.round() == 0 ? l10n.sameAsBefore : l10n.vsWeekBefore('${diff > 0 ? '+' : '−'}${_fmt(u, diff.abs())}'),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 12),
          child: Seg<TrainingMetric>(
            values: TrainingMetric.values,
            selected: _metric,
            label: (m) => m.label,
            onChanged: (m) => setState(() => _metric = m),
          ),
        ),
        switch (_metric) {
          TrainingMetric.sets => SetRose(weeks: weeks, splits: splits, selected: i, onSelect: select),
          TrainingMetric.volume => VolumeLines(
            weeks: weeks,
            splits: splits,
            selected: i,
            onSelect: select,
            format: format,
          ),
          TrainingMetric.energy => BurnCalendar(weeks: weeks, selected: i, onSelect: select, format: u.energyWithUnit),
        },
        // The legend carries the numbers of the selected week.
        if (shown.isNotEmpty)
          ChartLegend([
            for (final k in ExerciseCategory.values)
              if (shown.contains(k)) (ChartLegend.square(k.tint(c)), '${k.label} ${format(ofWeek[k] ?? 0)}'),
          ]),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ArrowButton('‹', fontSize: 18, onTap: weeks.first.monday.isAfter(start) ? () => _turn(1) : null),
            Text(DateFmt.range(weeks.first.monday, weeks.last.monday.addDays(6)), style: AppText.tiny(c)),
            ArrowButton('›', fontSize: 18, onTap: _page > 0 ? () => _turn(-1) : null),
          ],
        ),
        SectionLabel(
          _weekLabel(week, today),
          top: 10,
          trailing: TextLink(
            '＋ ${l10n.workout}',
            size: 13,
            // In an older week its last day, else today.
            onTap: () =>
                logWorkout(context, ref, day: [week.monday.addDays(6), today].reduce((a, b) => a.isBefore(b) ? a : b)),
          ),
        ),
        if (week.isEmpty) EmptyState(l10n.nothingInWeek, top: 8) else Hairlines(top: 6, children: _rows(week, u)),
      ],
    );
  }

  void _turn(int by) => setState(() {
    _page += by;
    _monday = null;
  });

  String _weekLabel(TrainingWeek w, DateTime today) =>
      w.monday == mondayOf(today) ? l10n.thisWeek : DateFmt.range(w.monday, w.monday.addDays(6));

  String _fmt(Units u, double v) => switch (_metric) {
    TrainingMetric.sets => v.round().toString(),
    TrainingMetric.volume => u.weightOut(v).grouped,
    TrainingMetric.energy => u.fmtEnergy(v),
  };

  String _unit(Units u, double value) => switch (_metric) {
    TrainingMetric.sets => l10n.setsInline(value.round()),
    TrainingMetric.volume => u.w,
    TrainingMetric.energy => u.e,
  };

  /// Newest first; an activity has no time and follows the workouts of its day.
  List<Widget> _rows(TrainingWeek w, Units u) {
    final rows = [
      for (final s in w.sessions)
        (
          at: s.startedAt,
          row: ListRow(
            title: s.displayName,
            subtitle: '${DateFmt.dayLong(s.startedAt)} · ${l10n.setsCount(s.sets.length)}',
            trailing: s.prCount == 0
                ? null
                : Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Tag(l10n.prCount(s.prCount), tone: TagTone.amber),
                  ),
            trailingText: s.kcalBurned == null ? null : u.energyWithUnit(s.kcalBurned!),
            onTap: () => Routes.push(context, SessionSummaryScreen(id: s.id!)),
          ),
        ),
      for (final a in w.activities)
        (
          at: a.day.dateOnly,
          row: ListRow(
            title: a.name,
            subtitle: '${DateFmt.dayLong(a.day)} · ${l10n.activityInline}',
            trailingText: u.energyWithUnit(a.kcal),
            onTap: () => showActivitySheet(context, day: a.day),
          ),
        ),
    ]..sort((a, b) => b.at.compareTo(a.at));
    return [for (final r in rows) r.row];
  }
}
