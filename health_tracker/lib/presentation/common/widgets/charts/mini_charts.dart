import 'package:flutter/material.dart';

import '../../../../config/theme.dart';

/// Thin bar split by share, e.g. the muscle groups of a workout.
class SplitBar extends StatelessWidget {
  const SplitBar(this.parts, {super.key, this.top = 10, this.height = 4});
  final List<(int, Color)> parts;
  final double top;
  final double height;

  @override
  Widget build(BuildContext context) {
    final shown = parts.where((p) => p.$1 > 0).toList();
    if (shown.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Row(
        children: [
          for (final (i, (share, color)) in shown.indexed) ...[
            if (i > 0) const SizedBox(width: 2),
            Expanded(
              flex: share,
              child: Container(
                height: height,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(height / 2)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Counts per period as slim columns with their labels; the last one is the current period.
class CountBars extends StatelessWidget {
  const CountBars(this.counts, {super.key, required this.labels, this.top = 26, this.height = 64});
  final List<int> counts;
  final List<String> labels;
  final double top;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final max = counts.fold(1, (a, b) => a > b ? a : b);
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, n) in counts.indexed) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    children: [
                      Text(n == 0 ? '' : '$n', style: AppText.caption(c)),
                      const SizedBox(height: 4),
                      Container(
                        height: n == 0 ? 2 : 4 + (height - 4) * n / max,
                        decoration: BoxDecoration(
                          color: n == 0
                              ? c.line
                              : i == counts.length - 1
                              ? c.accent
                              : c.accent.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(n == 0 ? 1 : 4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (final (i, l) in labels.indexed) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: Text(l, style: AppText.caption(c), textAlign: TextAlign.center, softWrap: false),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Full-width curve over time with a soft fill: the shape matters, so there is no grid. Amber dots are records.
class TrendChart extends StatelessWidget {
  const TrendChart(this.points, {super.key, this.marks = const {}, this.step = false, this.height = 72});

  /// Oldest first.
  final List<(DateTime, double)> points;
  final Set<int> marks;

  /// Holds each value until the next point.
  final bool step;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: CustomPaint(size: Size.infinite, painter: _TrendPainter(points, marks, step, context.c)),
  );
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter(this.points, this.marks, this.step, this.c);
  final List<(DateTime, double)> points;
  final Set<int> marks;
  final bool step;
  final AppColors c;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    const r = 4.0;
    final values = points.map((p) => p.$2);
    final lo = values.reduce((a, b) => a < b ? a : b);
    final span = values.reduce((a, b) => a > b ? a : b) - lo;
    final t0 = points.first.$1;
    final time = points.last.$1.difference(t0).inMinutes;
    final floor = size.height - 14;
    Offset at(int i) => Offset(
      r + (time == 0 ? i / (points.length - 1) : points[i].$1.difference(t0).inMinutes / time) * (size.width - 2 * r),
      span == 0 ? size.height / 2 : floor - (points[i].$2 - lo) / span * (floor - r - 1),
    );
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < points.length; i++) {
      if (step) path.lineTo(at(i).dx, at(i - 1).dy);
      path.lineTo(at(i).dx, at(i).dy);
    }
    final area = Path.from(path)
      ..lineTo(at(points.length - 1).dx, size.height)
      ..lineTo(at(0).dx, size.height)
      ..close();
    canvas
      ..drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [c.accent.withValues(alpha: 0.22), c.accent.withValues(alpha: 0)],
          ).createShader(Offset.zero & size),
      )
      ..drawPath(
        path,
        Paint()
          ..color = c.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    void dot(int i, Color color) => canvas
      ..drawCircle(at(i), r, Paint()..color = c.bg)
      ..drawCircle(at(i), r - 1, Paint()..color = color);
    if (!marks.contains(points.length - 1)) dot(points.length - 1, c.accent);
    for (final i in marks) {
      dot(i, c.amber);
    }
  }

  @override
  bool shouldRepaint(_TrendPainter old) => old.points != points || old.marks != marks || old.step != step || old.c != c;
}

/// Tiny trend line without axes; the last value gets a dot.
class Sparkline extends StatelessWidget {
  const Sparkline(this.values, {super.key, this.color, this.width = 44, this.height = 18});
  final List<double> values;

  /// The accent colour when null.
  final Color? color;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => values.length < 2
      ? const SizedBox.shrink()
      : CustomPaint(size: Size(width, height), painter: _SparkPainter(values, color ?? context.c.accent));
}

class _SparkPainter extends CustomPainter {
  const _SparkPainter(this.values, this.color);
  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const r = 2.0;
    final lo = values.reduce((a, b) => a < b ? a : b);
    final hi = values.reduce((a, b) => a > b ? a : b);
    final span = hi - lo;
    Offset at(int i) => Offset(
      r + i / (values.length - 1) * (size.width - 2 * r),
      span == 0 ? size.height / 2 : r + (1 - (values[i] - lo) / span) * (size.height - 2 * r),
    );
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(at(values.length - 1), r, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparkPainter old) => old.values != values || old.color != color;
}
