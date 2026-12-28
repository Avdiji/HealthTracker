import 'package:flutter/material.dart';

import '../../../config/theme.dart';
import '../../../core/exercises/domain/exercise_entity.dart';
import '../../../core/progress/domain/training_week_entity.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../common/widgets/widgets.dart';

typedef CategorySplits = List<List<(ExerciseCategory, double)>>;

double _maxOf(Iterable<double> v) => v.fold(0, (a, b) => a > b ? a : b);

/// What the history charts share: one tappable slot per week, the selected one underlined, month names below.
class _WeekSlots extends StatelessWidget {
  const _WeekSlots({
    required this.weeks,
    required this.selected,
    required this.onSelect,
    required this.slot,
    this.left = 0,
    this.right = 0,
  });

  final List<TrainingWeek> weeks;
  final int selected;
  final ValueChanged<int> onSelect;
  final Widget Function(int i) slot;

  /// Room for labels beside the slots.
  final double left;
  final double right;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: EdgeInsets.only(left: left, right: right),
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
                  child: Column(
                    children: [
                      slot(i),
                      const SizedBox(height: 5),
                      Container(width: 14, height: 1.5, color: i == selected ? c.text : Colors.transparent),
                      const SizedBox(height: 3),
                      Text(
                        i == 0 || weeks[i - 1].monday.month != w.monday.month ? DateFmt.monthShort(w.monday) : '',
                        style: AppText.caption(c),
                        softWrap: false,
                        overflow: TextOverflow.visible,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Lines at the maximum and half of it, with their values. [namesRight] leaves the right side to the names of the
/// lines: only the maximum is shown then, on the left.
class _Grid extends StatelessWidget {
  const _Grid({
    required this.max,
    required this.height,
    required this.format,
    required this.child,
    this.namesRight = 0,
  });
  final double max;
  final double height;
  final String Function(double) format;
  final double namesRight;
  final Widget child;

  static const top = 14.0;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final lines = [if (max > 0) 1.0, if (max > 0 && namesRight == 0) 0.5];
    return Stack(
      children: [
        for (final f in lines)
          Positioned(
            left: 0,
            right: namesRight,
            top: top + height * (1 - f),
            child: Container(height: 1, color: c.line),
          ),
        Padding(
          padding: const EdgeInsets.only(top: top),
          child: child,
        ),
        for (final f in lines)
          Positioned(
            left: namesRight > 0 ? 0 : null,
            right: namesRight > 0 ? null : 0,
            top: height * (1 - f),
            child: IgnorePointer(child: Text(format(max * f), style: AppText.caption(c).copyWith(fontSize: 10))),
          ),
      ],
    );
  }
}

/// Sets: stacked columns per category, with the training days of the week as dots below (Monday on top).
class SetColumns extends StatelessWidget {
  const SetColumns({
    super.key,
    required this.weeks,
    required this.splits,
    required this.selected,
    required this.onSelect,
    required this.format,
  });

  final List<TrainingWeek> weeks;

  /// One split per week.
  final CategorySplits splits;
  final int selected;
  final ValueChanged<int> onSelect;
  final String Function(double) format;

  static const _height = 180.0;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final max = _maxOf(splits.map((s) => s.fold(0.0, (a, p) => a + p.$2)));
    return _Grid(
      max: max,
      height: _height,
      format: format,
      child: _WeekSlots(
        weeks: weeks,
        selected: selected,
        onSelect: onSelect,
        slot: (i) => Column(
          children: [
            SizedBox(
              height: _height,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (splits[i].isEmpty) Container(height: 2, color: c.line),
                    for (final (k, v) in splits[i].reversed)
                      Container(
                        height: v / max * _height,
                        padding: const EdgeInsets.only(top: 2),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Color.lerp(c.bg, k.tint(c), i == selected ? 1 : 0.55),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            for (final n in weeks[i].workoutsPerDay)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: StatusDot(
                  n == 0
                      ? c.line
                      : i == selected
                      ? c.text
                      : c.mute,
                  size: 6,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Volume: one line per category, named at its end; the selected week is marked on every line.
class VolumeLines extends StatelessWidget {
  const VolumeLines({
    super.key,
    required this.weeks,
    required this.splits,
    required this.selected,
    required this.onSelect,
    required this.format,
  });

  final List<TrainingWeek> weeks;
  final CategorySplits splits;
  final int selected;
  final ValueChanged<int> onSelect;
  final String Function(double) format;

  static const _height = 220.0;
  static const _labels = 40.0;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    // The running week only counts once something is logged, otherwise every line would drop to zero.
    final open = weeks.last.sessions.isEmpty && weeks.last.monday == mondayOf(Days.today);
    final count = open ? weeks.length - 1 : weeks.length;
    final lines = [
      for (final k in ExerciseCategory.values)
        if (splits.any((s) => s.any((p) => p.$1 == k)))
          (
            k.label,
            k.tint(c),
            [for (final s in splits.take(count)) s.where((p) => p.$1 == k).fold(0.0, (a, p) => a + p.$2)],
          ),
    ];
    final max = _maxOf(lines.expand((l) => l.$3));
    return _Grid(
      max: max,
      height: _height,
      format: format,
      namesRight: _labels,
      child: CustomPaint(
        painter: _LinesPainter(lines, max, weeks.length, selected, c),
        child: _WeekSlots(
          weeks: weeks,
          selected: selected,
          onSelect: onSelect,
          right: _labels,
          slot: (_) => const SizedBox(height: _height, width: double.infinity),
        ),
      ),
    );
  }
}

class _LinesPainter extends CustomPainter {
  const _LinesPainter(this.lines, this.max, this.slots, this.selected, this.c);
  final List<(String, Color, List<double>)> lines;
  final double max;
  final int slots;
  final int selected;
  final AppColors c;

  @override
  void paint(Canvas canvas, Size size) {
    const h = VolumeLines._height;
    final slot = (size.width - VolumeLines._labels) / slots;
    double x(int i) => (i + 0.5) * slot;
    double y(double v) => max == 0 ? h : h - v / max * h;

    canvas
      ..drawLine(const Offset(0, h), Offset(size.width - VolumeLines._labels, h), Paint()..color = c.line)
      ..drawLine(Offset(x(selected), 0), Offset(x(selected), h), Paint()..color = c.mute.withValues(alpha: 0.5));

    for (final (_, color, v) in lines) {
      final path = Path()..moveTo(x(0), y(v.first));
      for (var i = 1; i < v.length; i++) {
        path.lineTo(x(i), y(v[i]));
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }
    for (final (_, color, v) in lines) {
      if (selected >= v.length) continue;
      final o = Offset(x(selected), y(v[selected]));
      canvas
        ..drawCircle(o, 6, Paint()..color = c.bg)
        ..drawCircle(o, 4, Paint()..color = color);
    }

    // Names at the line ends, top to bottom, pushed apart where lines end close together.
    final ends = [...lines]..sort((a, b) => b.$3.last.compareTo(a.$3.last));
    const gap = 13.0;
    final ys = [for (final l in ends) y(l.$3.last)];
    for (var i = 1; i < ys.length; i++) {
      if (ys[i] < ys[i - 1] + gap) ys[i] = ys[i - 1] + gap;
    }
    for (var i = ys.length - 1; i >= 0; i--) {
      final limit = i == ys.length - 1 ? h : ys[i + 1] - gap;
      if (ys[i] > limit) ys[i] = limit;
    }
    for (final (i, l) in ends.indexed) {
      final tp = TextPainter(
        text: TextSpan(text: l.$1, style: AppText.caption(c)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x(l.$3.length - 1) + 9, ys[i] - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(_LinesPainter old) => true;
}

/// Burned: a calendar heat map, one column per week and one square per day (Monday on top).
class BurnCalendar extends StatelessWidget {
  const BurnCalendar({
    super.key,
    required this.weeks,
    required this.selected,
    required this.onSelect,
    required this.format,
  });

  final List<TrainingWeek> weeks;
  final int selected;
  final ValueChanged<int> onSelect;

  /// Value with unit for the scale below.
  final String Function(double) format;

  static const _gutter = 20.0;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final today = Days.today;
    final days = [for (final w in weeks) w.kcalPerDay];
    final max = _maxOf(days.expand((d) => d));
    Color shade(double f) => f <= 0 ? c.line : Color.lerp(c.line, c.burn, 0.25 + 0.75 * f)!;
    Widget square(Color color) => DecoratedBox(
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
    );

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: LayoutBuilder(
        builder: (context, box) {
          final slot = (box.maxWidth - _gutter) / weeks.length;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  for (final (d, l) in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'].indexed)
                    Positioned(
                      left: 0,
                      top: slot * d,
                      height: slot,
                      child: Center(child: Text(l, style: AppText.caption(c))),
                    ),
                  _WeekSlots(
                    weeks: weeks,
                    selected: selected,
                    onSelect: onSelect,
                    left: _gutter,
                    slot: (i) => Column(
                      children: [
                        for (var d = 0; d < 7; d++)
                          Container(
                            width: slot,
                            height: slot,
                            padding: const EdgeInsets.all(2),
                            child: weeks[i].monday.addDays(d).isAfter(today)
                                ? null
                                : square(shade(max == 0 ? 0 : days[i][d] / max)),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text('0', style: AppText.caption(c)),
                  const SizedBox(width: 6),
                  for (final f in const [0.0, 0.25, 0.5, 0.75, 1.0])
                    Padding(
                      padding: const EdgeInsets.only(right: 3),
                      child: SizedBox.square(dimension: 10, child: square(shade(f))),
                    ),
                  const SizedBox(width: 3),
                  Text('${format(max)} a day', style: AppText.caption(c)),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
