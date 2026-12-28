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

enum _Tab { exercises, records, energy }

/// Progress overview: exercise trends, personal records, energy in vs. out (F-PR-*, F-NU-04).
class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  _Tab _tab = _Tab.exercises;
  ProgressRange _range = ProgressRange.m3;

  @override
  Widget build(BuildContext context) {
    return CalmScaffold(
      scroll: true,
      top: const TopRow(left: BackLink('Me')),
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 26),
          child: Seg<_Tab>(
            values: _Tab.values,
            selected: _tab,
            fontSize: 20,
            gap: 20,
            label: (t) => switch (t) {
              _Tab.exercises => 'Exercises',
              _Tab.records => 'Records',
              _Tab.energy => 'Energy',
            },
            onChanged: (t) => setState(() => _tab = t),
          ),
        ),
        ...switch (_tab) {
          _Tab.exercises => _exercises(),
          _Tab.records => _records(),
          _Tab.energy => _energy(),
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
          if (list.isEmpty) return const EmptyState('Log some workouts to see trends.');
          final up = list.where((t) => t.change > 0).length;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HeroNumber('$up', unit: 'of ${list.length}', top: 26),
              HeroLabel([up == 1 ? 'exercise got stronger' : 'exercises got stronger'], right: [_range.label]),
              const SizedBox(height: 10),
              for (final t in list)
                TrendPanel(
                  title: t.name,
                  value: t.best.label(w: u.fmtWeight, unit: u.w),
                  note: 'best · ${DateFmt.dayMonth(t.bestAt)}',
                  badge: t.change == 0
                      ? 'no change'
                      : switch (t.best.trackingType) {
                          TrackingType.repsWeight => '${u.weightOut(t.change).signed(1)} ${u.w}',
                          TrackingType.reps => '${t.change.signed(0)} reps',
                          TrackingType.time => '${t.change.signed(0)} s',
                          TrackingType.distance => '${t.change.signed(1)} ${exercises[t.exerciseId]?.unit ?? 'km'}',
                        },
                  badgeAccent: t.change > 0,
                  points: [for (final p in t.points) (p.at, p.value)],
                  marks: t.prIndices,
                  onTap: exercises[t.exerciseId] == null
                      ? null
                      : () => Routes.push(context, ExerciseDetailScreen(exercise: exercises[t.exerciseId]!)),
                ),
              ChartLegend([(ChartLegend.square(context.c.amber, round: true), 'personal record')]),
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
          if (list.isEmpty) return const EmptyState('No records yet. A set that beats every earlier one is a PR.');
          final now = Days.today;
          final months = [for (var i = 7; i >= 0; i--) DateTime(now.year, now.month - i)];
          final trends = ref.watch(exerciseTrendsProvider(ProgressRange.all)).value ?? const <ExerciseTrend>[];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HeroNumber('${list.length}', unit: list.length == 1 ? 'record' : 'records', top: 26),
              HeroLabel(['last: ${list.first.set.exerciseName}'], right: [DateFmt.relativeDays(list.first.at)]),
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
                    note: 'since ${DateFmt.dayMonth(t.points[t.prIndices.last].at)}',
                    badge: '${t.prIndices.length} ${t.prIndices.length == 1 ? 'record' : 'records'}',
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
        ['average daily balance · 4 weeks'],
        right: [if (bal != null) '≈ ${(bal * 7 / 7700).signed(2)} kg / week'],
      ),
      ThinLineChart(
        line: [for (final d in days) d.entries.isEmpty ? null : u.energyOut(d.eaten.kcal)],
        line2: [for (final d in days) d.out == null ? null : u.energyOut(d.out!.total)],
        xLabels: [DateFmt.dayMonth(from), DateFmt.dayMonth(to)],
      ),
      ChartLegend([(ChartLegend.bar(c.accent), 'eaten'), (ChartLegend.bar(c.mute, dashed: true), 'burned (estimate)')]),
      StatsRow([
        (avgIn == null ? '–' : u.fmtEnergy(avgIn), 'avg eaten'),
        (avgOut == null ? '–' : u.fmtEnergy(avgOut), 'avg burned'),
        ('${logged.length}', 'days logged'),
      ]),
      Padding(
        padding: const EdgeInsets.only(top: 18),
        child: Text(
          'Burned = BMR × activity + workouts + logged activities. An estimate, not a measurement.',
          style: AppText.tiny(c),
        ),
      ),
    ];
  }
}
