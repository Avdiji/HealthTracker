import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/nutrition/domain/daily_summary_entity.dart';
import '../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../core/nutrition/domain/food_stats.dart';
import '../../core/nutrition/state/daily_log_provider.dart';
import '../../core/nutrition/state/nutrition_goal_provider.dart';
import '../../core/progress/domain/progress_point_entity.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../utils/extensions/date_ext.dart';
import '../../utils/extensions/num_ext.dart';
import '../../utils/formatters/units.dart';
import '../common/widgets/widgets.dart';
import '../saved_foods/saved_list_screen.dart';

/// Food tab: statistics of what was eaten (F-NU-11). Food is only logged in the Overview.
class FoodStatsScreen extends ConsumerStatefulWidget {
  const FoodStatsScreen({super.key});

  @override
  ConsumerState<FoodStatsScreen> createState() => _FoodStatsScreenState();
}

class _FoodStatsScreenState extends ConsumerState<FoodStatsScreen> {
  static const _ranges = [ProgressRange.w1, ProgressRange.m1, ProgressRange.m3, ProgressRange.y1];

  ProgressRange _range = ProgressRange.m1;
  FoodMetric _metric = FoodMetric.energy;

  /// The tapped bar; null picks the latest one with something in it.
  int? _bar;

  @override
  Widget build(BuildContext context) {
    final today = Days.today;
    final showFat = ref.watch(settingsProvider).value?.showFat ?? false;
    final metric = _metric == FoodMetric.fat && !showFat ? FoodMetric.energy : _metric;
    return CalmScaffold(
      embedded: true,
      scroll: true,
      top: TopRow(
        left: Seg<ProgressRange>(
          values: _ranges,
          selected: _range,
          label: (r) => r.label,
          onChanged: (r) => setState(() {
            _range = r;
            _bar = null;
          }),
        ),
        right: TextLink(l10n.saved, size: 13, onTap: () => Routes.push(context, const SavedListScreen())),
      ),
      children: [
        AsyncView(
          ref.watch(foodLogRangeProvider((FoodStats.bucketStarts(_range, today).first, today))),
          builder: (entries) => _stats(context, FoodStats(metric, entries, range: _range, today: today), [
            for (final m in FoodMetric.values)
              if (m != FoodMetric.fat || showFat) m,
          ]),
        ),
      ],
    );
  }

  Widget _stats(BuildContext context, FoodStats s, List<FoodMetric> metrics) {
    final c = context.c;
    final u = ref.watch(unitsProvider);
    final target = s.metric.target(ref.watch(nutritionGoalProvider).value);
    final average = s.average;
    final energy = s.metric == FoodMetric.energy;
    String number(double v) => energy ? u.fmtEnergy(v) : v.round().grouped;
    String value(double v) => energy ? u.energyWithUnit(v) : l10n.gramsValue(number(v));
    String share(double part, double whole) => '${whole == 0 ? 0 : (part / whole * 100).round()} %';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HeroNumber(average == null ? '–' : number(average), top: 30),
        HeroLabel(
          [l10n.averagePerDay(energy ? u.e : l10n.unitG)],
          right: [if (target != null) l10n.targetValue(value(target))],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 20),
          child: Seg<FoodMetric>(
            values: metrics,
            selected: s.metric,
            label: _label,
            onChanged: (m) => setState(() => _metric = m),
          ),
        ),
        if (average == null)
          EmptyState(l10n.foodStatsEmpty, top: 30)
        else ...[
          ..._chart(s, target, u, value),
          StatsRow([
            if (target != null)
              ('${s.daysOnTarget(target)} / ${s.days.length}', l10n.daysOnTarget)
            else
              ('${s.days.length}', l10n.daysLogged(s.days.length)),
            ('${number(s.lowest!)} – ${number(s.highest!)}', l10n.lowestHighest),
          ]),
          SectionLabel(l10n.averageByMeal, top: 34),
          for (final meal in Meal.values.toList()..sort((a, b) => a.dayOrder.compareTo(b.dayOrder)))
            MacroBar(
              label: meal.label,
              labelWidth: 84,
              valueWidth: 104,
              fraction: average == 0 ? 0 : s.mealAverage(meal) / average,
              value: '${number(s.mealAverage(meal))} · ${share(s.mealAverage(meal), average)}',
            ),
          SectionLabel(l10n.topFoods, top: 34),
          Hairlines(
            top: 6,
            children: [
              for (final f in s.top(5))
                ListRow(
                  title: f.name,
                  subtitle: '${f.times}× · ${value(f.total)}',
                  trailing: Text(share(f.total, s.total), style: AppText.label(c)),
                ),
            ],
          ),
        ],
      ],
    );
  }

  List<Widget> _chart(FoodStats s, double? target, Units u, String Function(double) value) {
    final c = context.c;
    final bars = s.buckets;
    final selected = _bar ?? bars.lastIndexWhere((b) => b.average != null);
    final picked = bars[selected];
    final v = picked.average;
    double out(double v) => s.metric == FoodMetric.energy ? u.energyOut(v) : v;
    Color color(DayStatus? status) => switch (status) {
      DayStatus.under => c.under,
      DayStatus.over => c.amber,
      _ => c.accent,
    };
    DayStatus? status(double? v) => v == null || target == null ? null : s.metric.status(v, target);
    return [
      Padding(
        padding: const EdgeInsets.only(top: 18),
        child: Text(
          l10n.oneBarIs(switch (_range) {
            ProgressRange.w1 || ProgressRange.m1 => 'day',
            ProgressRange.m3 => 'week',
            _ => 'month',
          }),
          style: AppText.tiny(c),
        ),
      ),
      ValueBars(
        [for (final b in bars) b.average == null ? null : out(b.average!)],
        target: target == null ? null : out(target),
        labels: [for (final (i, b) in bars.indexed) _tick(i, b)],
        semantics: [for (final b in bars) '${_name(b)}: ${b.average == null ? l10n.nothingYet : value(b.average!)}'],
        top: 12,
        selected: selected,
        colors: [for (final b in bars) color(status(b.average))],
        onSelect: (i) => setState(() => _bar = i),
      ),
      if (target != null)
        ChartLegend([
          (ChartLegend.square(c.accent), l10n.onTarget),
          if (s.metric != FoodMetric.protein) (ChartLegend.square(c.amber), l10n.over),
          (ChartLegend.square(c.under), l10n.under),
        ]),
      HeroLabel(
        [_name(picked)],
        top: 14,
        right: v == null
            ? [l10n.nothingYet]
            : [Bold(value(v)), if (target != null) ' · ${out(v - target).signedGrouped}'],
        rightColor: status(v) == DayStatus.over ? c.amber : null,
      ),
    ];
  }

  static String _label(FoodMetric m) => switch (m) {
    FoodMetric.energy => l10n.energy,
    FoodMetric.protein => l10n.protein,
    FoodMetric.carbs => l10n.carbsShort,
    FoodMetric.fat => l10n.fat,
  };

  String _name(FoodBucket b) => switch (_range) {
    ProgressRange.w1 || ProgressRange.m1 => DateFmt.dayLong(b.from),
    ProgressRange.m3 => DateFmt.range(b.from, b.to),
    _ => '${DateFmt.month(b.from)} ${b.from.year}',
  };

  /// Under the bars, only as many as fit, counted from the newest. Never under the first one, where it is cut off.
  String? _tick(int i, FoodBucket b) {
    final back = FoodStats.bucketStarts(_range, Days.today).length - 1 - i;
    return switch (_range) {
      ProgressRange.w1 => DateFmt.weekdayLetters[b.from.weekday - 1],
      ProgressRange.m1 => back % 4 == 1 && i > 0 ? DateFmt.dayMonth(b.from) : null,
      ProgressRange.m3 => back % 4 == 1 ? DateFmt.dayMonth(b.from) : null,
      _ => back.isEven ? DateFmt.monthShort(b.from) : null,
    };
  }
}
