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

/// Sets per week as slim columns; the last one is the current week.
class WeekBars extends StatelessWidget {
  const WeekBars(this.sets, {super.key, required this.firstLabel, this.top = 26, this.height = 64});
  final List<int> sets;

  /// Under the first column; the last one says "this week".
  final String firstLabel;
  final double top;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final max = sets.fold(1, (a, b) => a > b ? a : b);
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, n) in sets.indexed) ...[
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
                              : i == sets.length - 1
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(firstLabel, style: AppText.caption(c)),
              Text('sets per week', style: AppText.caption(c)),
              Text('this week', style: AppText.caption(c)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Tiny trend line without axes; the last value gets a dot.
class Sparkline extends StatelessWidget {
  const Sparkline(this.values, {super.key, this.width = 44, this.height = 18});
  final List<double> values;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => values.length < 2
      ? const SizedBox.shrink()
      : CustomPaint(size: Size(width, height), painter: _SparkPainter(values, context.c.accent));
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
