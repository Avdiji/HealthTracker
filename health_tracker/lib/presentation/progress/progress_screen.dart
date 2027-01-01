import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/exercises/domain/exercise_entity.dart';
import '../../core/exercises/state/exercise_provider.dart';
import '../../core/nutrition/state/daily_log_provider.dart';
import '../../core/progress/domain/personal_record_entity.dart';
import '../../core/progress/domain/progress_point_entity.dart';
import '../../core/progress/state/progress_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../utils/extensions/date_ext.dart';
import '../../utils/extensions/num_ext.dart';
import '../common/widgets/widgets.dart';
import '../exercises/exercise_detail_screen.dart';
import 'widgets/trend_panel.dart';

enum ProgressTab { exercises, records, energy }

/// Progress overview: exercise trends, personal records, energy in vs. out (F-PR-*, F-NU-04).
class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key, this.tab = ProgressTab.exercises});
  final ProgressTab tab;

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  late ProgressTab _tab = widget.tab;
  ProgressRange _range = ProgressRange.m3;

  @override
  Widget build(BuildContext context) {
    return CalmScaffold(
      scroll: true,
      top: TopRow(left: BackLink(l10n.navMe)),
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 26),
          child: Seg<ProgressTab>(
            values: ProgressTab.values,
            selected: _tab,
            fontSize: 20,
            gap: 20,
            label: (t) => switch (t) {
              ProgressTab.exercises => l10n.exercises,
              ProgressTab.records => l10n.records,
              ProgressTab.energy => l10n.energy,
            },
            onChanged: (t) => setState(() => _tab = t),
          ),
        ),
        ...switch (_tab) {
          ProgressTab.exercises => _exercises(),
          ProgressTab.records => _records(),
          ProgressTab.energy => _energy(),
        },
      ],
    );
  }

  List<Widget> _exercises() {
    final u = ref.watch(unitsProvider);
    final exercises = {for (final e in ref.watch(exercisesProvider).value ?? const <Exercise>[]) e.id: e};
    return [
      Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Seg<ProgressRange>(
          values: ProgressRange.values,
          selected: _range,
          label: (r) => r.label,
          onChanged: (r) => setState(() => _range = r),
        ),
      ),
      AsyncView(
        ref.watch(exerciseTrendsProvider(_range)),
        builder: (list) {
          if (list.isEmpty) return EmptyState(l10n.trendsEmpty);
          final up = list.where((t) => t.change > 0).length;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HeroNumber('$up', unit: l10n.ofTotal('${list.length}'), top: 26),
              HeroLabel([l10n.gotStronger(up)], right: [_range.label]),
              const SizedBox(height: 10),
              for (final t in list)
                TrendPanel(
                  title: t.name,
                  value: t.best.label(w: u.fmtWeight, unit: u.w),
                  note: l10n.bestOn(DateFmt.dayMonth(t.bestAt)),
                  badge: t.change == 0
                      ? l10n.noChange
                      : switch (t.best.trackingType) {
                          TrackingType.repsWeight => '${u.weightOut(t.change).signed(1)} ${u.w}',
                          TrackingType.reps => l10n.repsValue(t.change.signed(0)),
                          TrackingType.time => l10n.secondsValue(t.change.signed(0)),
                          TrackingType.distance => l10n.valueWithUnit(
                            t.change.signed(1),
                            exercises[t.exerciseId]?.unitLabel ?? l10n.unitKm,
                          ),
                        },
                  badgeAccent: t.change > 0,
                  points: [for (final p in t.points) (p.at, p.value)],
                  marks: t.prIndices,
                  onTap: exercises[t.exerciseId] == null
                      ? null
                      : () => Routes.push(context, ExerciseDetailScreen(exercise: exercises[t.exerciseId]!)),
                ),
              ChartLegend([(ChartLegend.square(context.c.amber, round: true), l10n.personalRecord)]),
            ],
          );
        },
      ),
    ];
  }

  /// The best value so far at every session.
  static List<(DateTime, double)> _recordLine(ExerciseTrend t) {
    var best = double.negativeInfinity;
    return [for (final p in t.points) (p.at, best = p.value > best ? p.value : best)];
  }

  List<Widget> _records() {
    final u = ref.watch(unitsProvider);
    final exercises = {for (final e in ref.watch(exercisesProvider).value ?? const <Exercise>[]) e.id: e};
    return [
      AsyncView(
        ref.watch(personalRecordsProvider),
        builder: (list) {
          if (list.isEmpty) return EmptyState(l10n.recordsEmpty);
          final now = Days.today;
          final months = [for (var i = 7; i >= 0; i--) DateTime(now.year, now.month - i)];
          final trends = ref.watch(exerciseTrendsProvider(ProgressRange.all)).value ?? const <ExerciseTrend>[];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HeroNumber('${list.length}', unit: l10n.recordsUnit(list.length), top: 26),
              HeroLabel([l10n.lastExercise(list.first.set.exerciseName)], right: [DateFmt.relativeDays(list.first.at)]),
              CountBars(
                [for (final m in months) list.where((r) => r.at.monthStart == m).length],
                labels: [for (final m in months) DateFmt.monthShort(m)],
              ),
              const SizedBox(height: 14),
              for (final t in trends)
                if (t.prIndices.isNotEmpty)
                  TrendPanel(
                    title: t.name,
                    value: t.best.label(w: u.fmtWeight, unit: u.w),
                    note: l10n.sinceDay(DateFmt.dayMonth(t.points[t.prIndices.last].at)),
                    badge: l10n.personalRecordsCount(t.prIndices.length),
                    points: _recordLine(t),
                    marks: t.prIndices,
                    step: true,
                    onTap: exercises[t.exerciseId] == null
                        ? null
                        : () => Routes.push(context, ExerciseDetailScreen(exercise: exercises[t.exerciseId]!)),
                  ),
            ],
          );
        },
      ),
    ];
  }

  List<Widget> _energy() {
    final c = context.c;
    final u = ref.watch(unitsProvider);
    final to = Days.today;
    final from = to.addDays(-27);
    final days = ref.watch(summariesProvider((from, to)));
    final logged = days.where((d) => d.entries.isNotEmpty && d.out != null).toList();
    final avgIn = logged.map((d) => d.eaten.kcal).average;
    final avgOut = logged.map((d) => d.out!.total).average;
    final bal = avgIn == null || avgOut == null ? null : avgIn - avgOut;
    return [
      HeroNumber(bal == null ? '–' : bal.signedGrouped, unit: u.e, top: 26),
      HeroLabel(
        [l10n.averageBalance],
        right: [if (bal != null) l10n.perWeekApprox(l10n.kgValue((bal * 7 / 7700).signed(2)))],
      ),
      ThinLineChart(
        line: [for (final d in days) d.entries.isEmpty ? null : u.energyOut(d.eaten.kcal)],
        line2: [for (final d in days) d.out == null ? null : u.energyOut(d.out!.total)],
        xLabels: [DateFmt.dayMonth(from), DateFmt.dayMonth(to)],
      ),
      ChartLegend([
        (ChartLegend.bar(c.accent), l10n.eaten),
        (ChartLegend.bar(c.mute, dashed: true), l10n.burnedEstimate),
      ]),
      StatsRow([
        (avgIn == null ? '–' : u.fmtEnergy(avgIn), l10n.avgEaten),
        (avgOut == null ? '–' : u.fmtEnergy(avgOut), l10n.avgBurned),
        ('${logged.length}', l10n.daysLogged(logged.length)),
      ]),
      Padding(
        padding: const EdgeInsets.only(top: 18),
        child: Text(l10n.burnedExplained, style: AppText.tiny(c)),
      ),
    ];
  }
}
