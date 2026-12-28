import 'package:flutter/material.dart';

import '../../../config/theme.dart';
import '../../../core/exercises/domain/exercise_entity.dart';
import '../../../core/progress/domain/training_week_entity.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../common/widgets/widgets.dart';

/// Opaque, so grid lines don't shine through.
Color trainingTint(ExerciseCategory? k, AppColors c) =>
    Color.alphaBlend(k?.tint(c) ?? c.amber.withValues(alpha: 0.7), c.bg);

/// Stacked columns per week with the week's training days as dots underneath. Tap a column to select it.
class TrainingChart extends StatelessWidget {
  const TrainingChart({
    super.key,
    required this.weeks,
    required this.splits,
    required this.selected,
    required this.onSelect,
    required this.format,
    this.height = 190,
  });

  final List<TrainingWeek> weeks;

  /// One split per week.
  final List<List<(ExerciseCategory?, double)>> splits;
  final int selected;
  final ValueChanged<int> onSelect;

  /// Label of the grid lines.
  final String Function(double) format;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final max = splits.map((s) => s.fold(0.0, (a, p) => a + p.$2)).fold(0.0, (a, b) => a > b ? a : b);
    return Stack(
      children: [
        for (final f in const [1.0, 0.5])
          if (max > 0)
            Positioned(
              left: 0,
              right: 0,
              top: 14 + height * (1 - f),
              child: Container(height: 1, color: c.line),
            ),
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, w) in weeks.indexed)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == selected,
                    label: 'Week of ${DateFmt.dayMonth(w.monday)}',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelect(i),
                      child: _column(c, i, w, max),
                    ),
                  ),
                ),
            ],
          ),
        ),
        for (final f in const [1.0, 0.5])
          if (max > 0)
            Positioned(
              right: 0,
              top: height * (1 - f),
              child: IgnorePointer(child: Text(format(max * f), style: AppText.caption(c).copyWith(fontSize: 10))),
            ),
      ],
    );
  }

  Widget _column(AppColors c, int i, TrainingWeek w, double max) {
    final on = i == selected;
    final newMonth = i == 0 || weeks[i - 1].monday.month != w.monday.month;
    return Column(
      children: [
        SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (splits[i].isEmpty) Container(height: 2, color: c.line),
                for (final (k, v) in splits[i].reversed)
                  Container(
                    height: v / max * height,
                    padding: const EdgeInsets.only(top: 1.5),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Color.lerp(c.bg, trainingTint(k, c), on ? 1 : 0.55),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (final n in w.workoutsPerDay)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: StatusDot(n > 0 ? c.accent.withValues(alpha: on ? 1 : 0.55) : c.line, size: 6),
          ),
        const SizedBox(height: 5),
        Container(width: 14, height: 1.5, color: on ? c.accent : Colors.transparent),
        const SizedBox(height: 3),
        Text(newMonth ? DateFmt.monthShort(w.monday) : '', style: AppText.caption(c), softWrap: false),
      ],
    );
  }
}
