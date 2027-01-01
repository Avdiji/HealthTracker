import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../core/exercises/domain/exercise_entity.dart';
import '../../core/exercises/state/exercise_provider.dart';
import '../../core/progress/domain/exercise_stats_entity.dart';
import '../../core/progress/domain/progress_point_entity.dart';
import '../../core/progress/domain/progress_usecases.dart';
import '../../core/progress/state/progress_provider.dart';
import '../../core/sessions/domain/session_repo.dart';
import '../../core/sessions/domain/set_log_entity.dart';
import '../../core/sessions/state/active_session_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../utils/extensions/date_ext.dart';
import '../../utils/extensions/num_ext.dart';
import '../../utils/formatters/units.dart';
import '../common/widgets/widgets.dart';
import '../session/session_summary_screen.dart';
import 'exercise_editor_screen.dart';

/// One exercise: a thin line chart and totals of a range, then records, rep maxes and the record history of all time
/// (F-PR-01, F-PR-02, F-PR-08).
class ExerciseDetailScreen extends ConsumerStatefulWidget {
  const ExerciseDetailScreen({super.key, required this.exercise});
  final Exercise exercise;

  @override
  ConsumerState<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends ConsumerState<ExerciseDetailScreen> {
  ProgressMetric _metric = ProgressMetric.max;
  ProgressRange _range = ProgressRange.m3;

  String _fmt(Exercise e, Units u, double v) => switch (e.trackingType) {
    TrackingType.repsWeight => switch (_metric) {
      ProgressMetric.max => u.fmtWeight(v),
      ProgressMetric.volume => u.weightOut(v).grouped,
      ProgressMetric.reps => v.round().toString(),
    },
    TrackingType.reps => v.round().toString(),
    TrackingType.time => formatDuration(v.round()),
    TrackingType.distance => v.trim,
  };

  String _unit(Exercise e, Units u) => switch (e.trackingType) {
    TrackingType.repsWeight => _metric == ProgressMetric.reps ? l10n.repsUnit : u.w,
    TrackingType.reps => l10n.repsUnit,
    TrackingType.time => '',
    TrackingType.distance => e.unitLabel,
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
    final metric = weighted ? _metric : ProgressMetric.max;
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
          ref.watch(exerciseSetsProvider(e.id!)),
          builder: (sets) {
            if (sets.isEmpty) return EmptyState(l10n.noSetsInRange);
            final from = _range.from(DateTime.now());
            final d = ExerciseProgress.of(sets, metric, from: from);
            final stats = ExerciseStats.of(sets, from: from);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (d.points.isEmpty) EmptyState(l10n.noSetsInRange) else ..._chart(e, u, metric, d),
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
                if (d.points.isNotEmpty) ..._totals(e, u, stats.totals),
                ..._records(e, u, stats),
                if (stats.repMaxes.isNotEmpty) ...[
                  SectionLabel(l10n.repMaxes),
                  SubText(l10n.repMaxesHint),
                  Hairlines(
                    top: 10,
                    children: [for (final (n, s) in stats.repMaxes) _setRow(l10n.atLeastReps(n), s, e, u)],
                  ),
                ],
                if (d.records.isNotEmpty) ...[
                  SectionLabel(l10n.recordHistory),
                  Hairlines(
                    top: 6,
                    children: [
                      for (final r in d.records.take(8))
                        ListRow(title: _label(r.set, e, u), subtitle: '${DateFmt.full(r.at)} · ${r.sessionName}'),
                    ],
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  List<Widget> _chart(Exercise e, Units u, ProgressMetric metric, ExerciseProgress d) {
    final pts = d.points;
    return [
      HeroNumber(_fmt(e, u, pts.last.value), unit: _unit(e, u), top: 26),
      HeroLabel(
        [l10n.metricLastSession(metric.label)],
        right: [
          if (d.change != 0) _change('${d.change > 0 ? '+' : '−'}${_fmt(e, u, d.change.abs())} ${_unit(e, u)}'.trim()),
        ],
      ),
      ThinLineChart(
        key: ValueKey(_range), // another range starts at the newest workout again
        line: [for (final x in pts) x.value],
        prIndices: [
          for (var i = 0; i < pts.length; i++)
            if (d.records.any((r) => r.at.isSameDay(pts[i].at))) i,
        ],
        xLabels: [DateFmt.dayMonth(pts.first.at), if (pts.length > 1) DateFmt.dayMonth(pts.last.at)],
        tickLabel: (i) => pts[i].at.year == Days.today.year ? DateFmt.dayMonth(pts[i].at) : DateFmt.full(pts[i].at),
        gridLabel: (v) => _fmt(e, u, v),
      ),
    ];
  }

  List<Widget> _totals(Exercise e, Units u, ExerciseTotals t) => [
    SectionLabel(l10n.totalsIn(_range.label)),
    StatsRow([
      ('${t.workouts}', l10n.sessionsInline(t.workouts)),
      (t.perWeek.fixed(), l10n.perWeekInline),
      (DateFmt.dayMonth(t.lastAt!), l10n.lastTimeInline),
    ], top: 12),
    StatsRow([
      (t.sets.grouped, l10n.setsInline(t.sets)),
      if (t.reps > 0) (t.reps.grouped, l10n.repsUnit),
      if (t.volume > 0) (u.weightOut(t.volume).grouped, l10n.volumeInline(u.w)),
      if (t.durationSec > 0) (formatDuration(t.durationSec), l10n.totalTimeInline),
      if (t.distance > 0) (t.distance.trim, e.unitLabel),
    ], top: 18),
  ];

  List<Widget> _records(Exercise e, Units u, ExerciseStats s) {
    final repsOnly = e.trackingType == TrackingType.reps;
    return [
      SectionLabel(l10n.records),
      Hairlines(
        top: 6,
        children: [
          // Without weights the best set is the one with the most reps.
          if (s.bestSet != null && !repsOnly) _setRow(l10n.bestSet, s.bestSet!, e, u),
          if (s.maxReps != null) _setRow(l10n.maxReps, s.maxReps!, e, u),
          if (s.bestWorkout case final w?)
            _recordRow(
              e.trackingType == TrackingType.repsWeight ? l10n.bestVolumeWorkout : l10n.mostInWorkout,
              switch (e.trackingType) {
                TrackingType.repsWeight => l10n.valueWithUnit(u.weightOut(w.totals.volume).grouped, u.w),
                TrackingType.reps => l10n.repsValue(w.totals.reps.grouped),
                TrackingType.time => formatDuration(w.totals.durationSec),
                TrackingType.distance => l10n.valueWithUnit(w.totals.distance.trim, e.unitLabel),
              },
              w.at,
              w.sessionId,
              w.sessionName,
            ),
        ],
      ),
    ];
  }

  String _label(SetLog s, Exercise e, Units u) => s.label(w: u.fmtWeight, unit: u.w, distanceUnit: e.unitLabel);

  Widget _setRow(String title, DatedSet d, Exercise e, Units u) =>
      _recordRow(title, _label(d.set, e, u), d.at, d.sessionId, d.sessionName);

  /// Opens the workout it was done in, unless that one is still running.
  Widget _recordRow(String title, String value, DateTime at, int sessionId, String sessionName) => ListRow(
    title: title,
    subtitle: '${DateFmt.full(at)} · $sessionName',
    trailingText: value,
    trailingAccent: true,
    onTap: ref.watch(runningSessionProvider).value?.id == sessionId
        ? null
        : () => Routes.push(context, SessionSummaryScreen(id: sessionId)),
  );
}
