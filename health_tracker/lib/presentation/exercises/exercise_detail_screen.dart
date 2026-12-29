import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../core/exercises/domain/exercise_entity.dart';
import '../../core/exercises/state/exercise_provider.dart';
import '../../core/progress/domain/progress_point_entity.dart';
import '../../core/progress/state/progress_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../utils/extensions/date_ext.dart';
import '../../utils/extensions/num_ext.dart';
import '../../utils/formatters/units.dart';
import '../common/widgets/widgets.dart';
import 'exercise_editor_screen.dart';

/// One exercise: best set, a thin line chart over time, PR list (F-PR-01 / F-PR-02).
class ExerciseDetailScreen extends ConsumerStatefulWidget {
  const ExerciseDetailScreen({super.key, required this.exercise});
  final Exercise exercise;

  @override
  ConsumerState<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends ConsumerState<ExerciseDetailScreen> {
  ProgressMetric _metric = ProgressMetric.max;
  ProgressRange _range = ProgressRange.m3;

  String _fmt(Units u, double v) => switch (widget.exercise.trackingType) {
    TrackingType.repsWeight => _metric == ProgressMetric.volume ? u.weightOut(v).grouped : u.fmtWeight(v),
    TrackingType.reps => v.round().toString(),
    TrackingType.time => formatDuration(v.round()),
    TrackingType.distance => v.trim,
  };

  String _unit(Units u) => switch (widget.exercise.trackingType) {
    TrackingType.repsWeight => u.w,
    TrackingType.reps => l10n.repsUnit,
    TrackingType.time => '',
    TrackingType.distance => widget.exercise.unitLabel,
  };

  /// "+5 kg in 3M"
  String _change(String change) =>
      _range == ProgressRange.all ? l10n.changeOverall(change) : l10n.changeInRange(change, _range.label);

  @override
  Widget build(BuildContext context) {
    final u = ref.watch(unitsProvider);
    // The library copy, so a rename or type change shows right after editing.
    final e =
        ref.watch(exercisesProvider).value?.where((x) => x.id == widget.exercise.id).firstOrNull ?? widget.exercise;
    final weighted = e.trackingType == TrackingType.repsWeight;
    final p = ref.watch(exerciseProgressProvider((e.id!, weighted ? _metric : ProgressMetric.max, _range)));
    return CalmScaffold(
      scroll: true,
      top: TopRow(
        left: BackLink(l10n.library),
        right: TextLink(
          l10n.edit,
          size: 13,
          onTap: () => Routes.push(
            context,
            ExerciseEditorScreen(
              exercise: e,
              onDeleted: () {
                if (context.mounted) Navigator.pop(context);
              },
            ),
          ),
        ),
      ),
      children: [
        ScreenTitle(e.name, size: 24),
        SubText(e.subtitle),
        AsyncView(
          p,
          builder: (d) {
            if (d.points.isEmpty) return EmptyState(l10n.noSetsInRange);
            final pts = d.points;
            final prIdx = [
              for (var i = 0; i < pts.length; i++)
                if (d.records.any((r) => r.at.isSameDay(pts[i].at))) i,
            ];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HeroNumber(_fmt(u, pts.last.value), unit: _unit(u), top: 26),
                HeroLabel(
                  [l10n.metricLastSession((weighted ? _metric : ProgressMetric.max).label)],
                  right: [
                    if (d.change != 0)
                      _change('${d.change > 0 ? '+' : '−'}${_fmt(u, d.change.abs())} ${_unit(u)}'.trim()),
                  ],
                ),
                ThinLineChart(
                  line: [for (final x in pts) x.value],
                  prIndices: prIdx,
                  xLabels: [DateFmt.dayMonth(pts.first.at), if (pts.length > 1) DateFmt.dayMonth(pts.last.at)],
                  gridLabel: (v) => _fmt(u, v),
                ),
                if (d.best != null)
                  StatsRow([
                    (d.best!.label(w: u.fmtWeight, unit: u.w), l10n.bestSet),
                    if (weighted && d.best!.e1rm != null) (u.fmtWeight(d.best!.e1rm!), l10n.e1rmUnit(u.w)),
                    ('${pts.length}', l10n.sessionsInline(pts.length)),
                  ]),
                if (d.records.isNotEmpty) ...[
                  SectionLabel(l10n.personalRecords),
                  Hairlines(
                    top: 6,
                    children: [
                      for (final r in d.records.take(8))
                        ListRow(
                          title: r.set.label(w: u.fmtWeight, unit: u.w),
                          subtitle: '${DateFmt.full(r.at)} · ${r.sessionName}',
                        ),
                    ],
                  ),
                ],
              ],
            );
          },
        ),
        if (weighted)
          Padding(
            padding: const EdgeInsets.only(top: 22),
            child: Seg<ProgressMetric>(
              values: ProgressMetric.values,
              selected: _metric,
              label: (m) => m.label,
              onChanged: (m) => setState(() => _metric = m),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Seg<ProgressRange>(
            values: ProgressRange.values,
            selected: _range,
            label: (r) => r.label,
            onChanged: (r) => setState(() => _range = r),
          ),
        ),
      ],
    );
  }
}
