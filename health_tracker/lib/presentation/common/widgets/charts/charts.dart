import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

import '../../../../config/theme.dart';
import '../../../../l10n/date_fmt.dart';
import '../../../../l10n/l10n.dart';
import '../../../../utils/extensions/num_ext.dart';

/// One thin teal line (plus an optional dashed second line and raw dots), as in the progress mockups.
class ThinLineChart extends StatelessWidget {
  const ThinLineChart({
    super.key,
    required this.line,
    this.line2,
    this.dots,
    this.grid = const [],
    this.min,
    this.max,
    this.height = 150,
    this.fill = false,
    this.markLast = true,
    this.prIndices = const [],
    this.xLabels = const [],
    this.gridLabel,
    this.top = 26,
    this.tickLabel,
  });

  /// Room per point of a scrolling chart, and points per date under it.
  static const _gap = 24.0, _tickEvery = 4;

  final List<double?> line;
  final List<double?>? line2;
  final List<double?>? dots;
  final List<double> grid;
  final double? min;
  final double? max;
  final double height;
  final bool fill;
  final bool markLast;
  final List<int> prIndices;
  final List<String> xLabels;
  final String Function(double)? gridLabel;
  final double top;

  /// Makes a long chart scroll sideways instead of squeezing it, starting at the newest point. Names the points under
  /// it, where [xLabels] are for a chart that fits.
  final String Function(int i)? tickLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final all = [...line, ...?line2, ...?dots].whereType<double>().toList();
    if (all.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(top: top),
        child: SizedBox(
          height: height,
          child: Center(child: Text(l10n.notEnoughData, style: AppText.small(c))),
        ),
      );
    }
    var lo = min ?? all.reduce(math.min);
    var hi = max ?? all.reduce(math.max);
    if (hi - lo < 1e-6) {
      lo -= 1;
      hi += 1;
    }
    final pad = (hi - lo) * 0.08;
    if (min == null) lo -= pad;
    if (max == null) hi += pad;
    final g = grid.isNotEmpty ? grid : _niceGrid(lo, hi);
    _LinePainter painter({bool lines = true, bool grid = true}) => _LinePainter(
      c: c,
      line: lines ? line : const [],
      line2: lines ? line2 : null,
      dots: lines ? dots : null,
      grid: grid ? g : const [],
      lo: lo,
      hi: hi,
      fill: fill,
      markLast: markLast,
      prIndices: prIndices,
      gridLabel: gridLabel ?? (v) => v.abs() >= 1000 ? v.round().toString() : _trim(v),
    );
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: LayoutBuilder(
        builder: (context, box) => tickLabel != null && (line.length - 1) * _gap > box.maxWidth
            ? _scrolling(context, painter(lines: false), painter(grid: false))
            : _fitting(c, painter()),
      ),
    );
  }

  /// The grid and its values stay, the line and its dates move.
  Widget _scrolling(BuildContext context, _LinePainter grid, _LinePainter lines) {
    const inset = 5.0; // for the ring around the last point
    final last = line.length - 1;
    final style = TextStyle(fontSize: 10, color: context.c.mute);
    return SizedBox(
      height: height + 22,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: height,
            child: CustomPaint(painter: grid),
          ),
          ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false, dragDevices: PointerDeviceKind.values.toSet()),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: SizedBox(
                width: last * _gap + 2 * inset,
                child: Stack(
                  children: [
                    Positioned(
                      left: inset,
                      right: inset,
                      top: 0,
                      height: height,
                      child: CustomPaint(painter: lines),
                    ),
                    Positioned(right: 0, bottom: 0, child: Text(tickLabel!(last), style: style)),
                    // Not at the very start, where a date would be cut off.
                    for (var i = last - _tickEvery; i > 1; i -= _tickEvery)
                      Positioned(
                        left: inset + (i - _tickEvery / 2) * _gap,
                        width: _tickEvery * _gap,
                        bottom: 0,
                        child: Text(tickLabel!(i), style: style, textAlign: TextAlign.center),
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

  Widget _fitting(AppColors c, _LinePainter painter) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: height,
          child: CustomPaint(painter: painter),
        ),
        if (xLabels.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [for (final l in xLabels) Text(l, style: TextStyle(fontSize: 10, color: c.mute))],
            ),
          ),
      ],
    );
  }

  static String _trim(double v) => v == v.roundToDouble() ? v.grouped : v.trim;

  static List<double> _niceGrid(double lo, double hi) {
    final span = hi - lo;
    final raw = span / 3;
    final mag = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    final step = [1, 2, 2.5, 5, 10].map((m) => m * mag).firstWhere((s) => s >= raw, orElse: () => 10 * mag);
    final first = (lo / step).ceil() * step;
    return [for (var v = first; v <= hi; v += step) v];
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter({
    required this.c,
    required this.line,
    required this.line2,
    required this.dots,
    required this.grid,
    required this.lo,
    required this.hi,
    required this.fill,
    required this.markLast,
    required this.prIndices,
    required this.gridLabel,
  });

  final AppColors c;
  final List<double?> line;
  final List<double?>? line2;
  final List<double?>? dots;
  final List<double> grid;
  final double lo;
  final double hi;
  final bool fill;
  final bool markLast;
  final List<int> prIndices;
  final String Function(double) gridLabel;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 0.0;
    final w = size.width, h = size.height;
    final n = [line.length, line2?.length ?? 0, dots?.length ?? 0].reduce(math.max);
    double x(int i) => n <= 1 ? w / 2 : left + (w - left) * i / (n - 1);
    double y(double v) => h - (v - lo) / (hi - lo) * h;

    final gridPaint = Paint()
      ..color = c.line
      ..strokeWidth = 1;
    for (final g in grid) {
      final gy = y(g);
      canvas.drawLine(Offset(0, gy), Offset(w, gy), gridPaint);
      final tp = TextPainter(
        text: TextSpan(
          text: gridLabel(g),
          style: TextStyle(color: c.mute, fontSize: 10, fontFamily: AppText.family),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(w - tp.width, gy - tp.height - 1));
    }

    Path pathOf(List<double?> l) {
      final p = Path();
      var started = false;
      for (var i = 0; i < l.length; i++) {
        final v = l[i];
        if (v == null) continue;
        if (!started) {
          p.moveTo(x(i), y(v));
          started = true;
        } else {
          p.lineTo(x(i), y(v));
        }
      }
      return p;
    }

    if (dots != null) {
      final dp = Paint()..color = c.mute.withValues(alpha: 0.55);
      for (var i = 0; i < dots!.length; i++) {
        if (dots![i] != null) canvas.drawCircle(Offset(x(i), y(dots![i]!)), 2.2, dp);
      }
    }

    if (line2 != null) {
      final p = pathOf(line2!);
      final paint = Paint()
        ..color = c.mute
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;
      for (final m in p.computeMetrics()) {
        for (var d = 0.0; d < m.length; d += 6) {
          canvas.drawPath(m.extractPath(d, math.min(d + 3, m.length)), paint);
        }
      }
    }

    final main = pathOf(line);
    if (fill) {
      final idx = [
        for (var i = 0; i < line.length; i++)
          if (line[i] != null) i,
      ];
      if (idx.length > 1) {
        final f = Path.from(main)
          ..lineTo(x(idx.last), h)
          ..lineTo(x(idx.first), h)
          ..close();
        canvas.drawPath(f, Paint()..color = c.accent.withValues(alpha: 0.08));
      }
    }
    canvas.drawPath(
      main,
      Paint()
        ..color = c.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round,
    );
    for (final i in prIndices) {
      if (i < line.length && line[i] != null) {
        canvas.drawCircle(Offset(x(i), y(line[i]!)), 3, Paint()..color = c.accent);
      }
    }
    if (markLast) {
      final last = [
        for (var i = 0; i < line.length; i++)
          if (line[i] != null) i,
      ].lastOrNull;
      if (last != null) {
        final o = Offset(x(last), y(line[last]!));
        canvas.drawCircle(o, 4, Paint()..color = c.bg);
        canvas.drawCircle(
          o,
          4,
          Paint()
            ..color = c.accent
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) => true;
}

/// Tappable columns with a grid and an optional dashed target line (Food tab). Null leaves the slot empty.
class ValueBars extends StatelessWidget {
  const ValueBars(
    this.values, {
    super.key,
    required this.labels,
    required this.semantics,
    required this.selected,
    required this.onSelect,
    this.target,
    required this.colors,
    this.height = 170,
    this.top = 24,
  });

  final List<double?> values;

  /// Under the columns; null where there is no room for one.
  final List<String?> labels;

  /// Read out for each column.
  final List<String> semantics;
  final int selected;
  final ValueChanged<int> onSelect;
  final double? target;

  /// One per column.
  final List<Color> colors;
  final double height;
  final double top;

  /// Room for the grid values on the right.
  static const _gutter = 38.0, _footer = 26.0;

  /// Wide enough to tap. When the columns don't fit, they scroll sideways, starting at the newest.
  static const _minSlot = 24.0;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final max = [1.0, target ?? 0, ...values.whereType<double>()].reduce(math.max) * 1.08;
    final style = TextStyle(fontSize: 10, color: c.mute);
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: SizedBox(
        height: height + _footer,
        child: LayoutBuilder(
          builder: (context, box) {
            final room = box.maxWidth - _gutter;
            final slot = math.max(_minSlot, room / values.length);
            final columns = SizedBox(width: slot * values.length, child: _columns(c, style, slot, max));
            return Stack(
              children: [
                for (final g in ThinLineChart._niceGrid(0, max)) ...[
                  Positioned(
                    left: 0,
                    right: _gutter,
                    top: height * (1 - g / max),
                    child: Container(height: 1, color: c.line),
                  ),
                  Positioned(
                    right: 0,
                    top: height * (1 - g / max) - 7,
                    child: Text(g.grouped, style: style),
                  ),
                ],
                Positioned(
                  left: 0,
                  right: _gutter,
                  top: 0,
                  bottom: 0,
                  child: slot * values.length <= room + 0.5
                      ? columns
                      : ScrollConfiguration(
                          behavior: ScrollConfiguration.of(context)
                              .copyWith(scrollbars: false, dragDevices: PointerDeviceKind.values.toSet()),
                          child: SingleChildScrollView(
                            // Another range starts at its newest column again.
                            key: ValueKey(values.length),
                            scrollDirection: Axis.horizontal,
                            reverse: true,
                            child: columns,
                          ),
                        ),
                ),
                if (target != null)
                  Positioned(
                    left: 0,
                    right: _gutter,
                    top: height * (1 - target! / max),
                    child: IgnorePointer(
                      child: CustomPaint(size: const Size(double.infinity, 1), painter: _DashPainter(c.text)),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _columns(AppColors c, TextStyle style, double slot, double max) {
    final gap = math.min(slot * 0.3, 12.0);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (final (i, l) in labels.indexed)
          if (l != null)
            Positioned(
              left: slot * (i + 0.5) - 30,
              width: 60,
              top: height + 11,
              child: Text(l, style: style, textAlign: TextAlign.center, maxLines: 1, softWrap: false),
            ),
        Row(
          children: [
            for (final (i, v) in values.indexed)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: i == selected,
                  label: semantics[i],
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onSelect(i),
                    child: Container(
                      alignment: Alignment.bottomCenter,
                      margin: const EdgeInsets.only(bottom: _footer),
                      padding: EdgeInsets.symmetric(horizontal: gap / 2),
                      child: Container(
                        height: v == null ? 2 : math.max(3, height * v / max),
                        decoration: BoxDecoration(
                          color: v == null ? c.line : colors[i],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        // The selected one is underlined, as in the training charts.
        Positioned(
          left: slot * selected + gap / 2,
          width: slot - gap,
          top: height + 5,
          child: Container(height: 1.5, color: c.text),
        ),
      ],
    );
  }
}

/// One column of the week view: kcal per meal part and a workout marker.
final class WeekColumn {
  const WeekColumn({required this.label, required this.parts, this.workout = WorkoutMark.none, this.isToday = false});
  final String label;

  /// [breakfast, lunch, dinner & snacks] in kcal.
  final List<double> parts;
  final WorkoutMark workout;
  final bool isToday;
}

enum WorkoutMark { none, done }

/// Week columns split by meal, with a dashed target line (Day/Week/Month overview → Week).
class WeekColumns extends StatelessWidget {
  const WeekColumns({super.key, required this.columns, this.target, this.height = 230, this.top = 38, this.onTap});
  final List<WeekColumn> columns;
  final double? target;
  final double height;
  final double top;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    const footer = 26.0;
    final totals = columns.map((col) => col.parts.fold<double>(0, (a, b) => a + b));
    final max = [target ?? 0, ...totals].reduce(math.max) * 1.15;
    final scale = max <= 0 ? 0.0 : 1 / max;
    const opacities = [1.0, 0.6, 0.3];
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (context, cons) {
            final barArea = cons.maxHeight - footer;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                if (target != null && max > 0)
                  Positioned(
                    left: -4,
                    right: -4,
                    bottom: footer + barArea * target! * scale,
                    child: CustomPaint(
                      size: const Size(double.infinity, 1),
                      painter: _DashPainter(c.mute.withValues(alpha: 0.55)),
                    ),
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < columns.length; i++) ...[
                      if (i > 0) const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: onTap == null ? null : () => onTap!(i),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              () {
                                final col = columns[i];
                                final tot = col.parts.fold<double>(0, (a, b) => a + b);
                                final hgt = barArea * math.max(tot, max * 0.02) * scale;
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: Container(
                                    height: hgt.isFinite ? hgt : 0,
                                    color: c.line,
                                    child: tot <= 0
                                        ? null
                                        : Column(
                                            verticalDirection: VerticalDirection.up,
                                            children: [
                                              for (var j = 0; j < col.parts.length; j++)
                                                if (col.parts[j] > 0)
                                                  Expanded(
                                                    flex: (col.parts[j] / tot * 1000).round().clamp(1, 1000),
                                                    child: Container(
                                                      color: c.accent.withValues(alpha: opacities[j.clamp(0, 2)]),
                                                    ),
                                                  ),
                                            ],
                                          ),
                                  ),
                                );
                              }(),
                              const SizedBox(height: 8),
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: columns[i].workout == WorkoutMark.done ? c.text : null,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                columns[i].label,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: columns[i].isToday ? c.text : c.mute,
                                  fontWeight: columns[i].isToday ? FontWeight.w500 : FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 6) {
      canvas.drawLine(Offset(x, 0), Offset(math.min(x + 3, size.width), 0), p);
    }
  }

  @override
  bool shouldRepaint(covariant _DashPainter old) => old.color != color;
}

enum HeatStatus { outside, future, today, empty, under, onTarget, over }

final class HeatCell {
  const HeatCell(this.status, {this.workout = false, this.day});
  final HeatStatus status;
  final bool workout;
  final DateTime? day;
}

final class HeatRow {
  const HeatRow({required this.label, required this.cells, required this.value, required this.sub});
  final String label;
  final List<HeatCell> cells;
  final String value;
  final String sub;
}

/// Month heat map: one row per week, 7 tiles, workouts and average kcal on the right.
class MonthHeat extends StatelessWidget {
  const MonthHeat({super.key, required this.rows, this.onTapDay});
  final List<HeatRow> rows;
  final ValueChanged<DateTime>? onTapDay;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget tile(HeatCell cell) {
      final bg = switch (cell.status) {
        HeatStatus.outside => Colors.transparent,
        HeatStatus.future || HeatStatus.empty => c.line,
        HeatStatus.today => c.bg,
        HeatStatus.under => c.under,
        HeatStatus.onTarget => c.accent,
        HeatStatus.over => c.amber,
      };
      final border = cell.status == HeatStatus.today ? Border.all(color: c.accent, width: 1.5) : null;
      return GestureDetector(
        onTap: cell.day == null || onTapDay == null ? null : () => onTapDay!(cell.day!),
        child: Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(4), border: border),
          alignment: Alignment.center,
          child: cell.workout
              ? Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: cell.status == HeatStatus.today || cell.status == HeatStatus.empty ? c.accent : c.bg,
                  ),
                )
              : null,
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 30, bottom: 6),
          child: Row(
            children: [
              const SizedBox(width: 58),
              for (final (i, d) in DateFmt.weekdayLetters.indexed) ...[
                if (i > 0) const SizedBox(width: 5),
                SizedBox(
                  width: 16,
                  child: Text(
                    d,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 10, color: c.mute),
                  ),
                ),
              ],
            ],
          ),
        ),
        for (final (i, r) in rows.indexed)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 13),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: c.line),
                top: i == 0 ? BorderSide(color: c.line) : BorderSide.none,
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 46,
                  child: Text(r.label, style: TextStyle(fontSize: 12, color: c.mute)),
                ),
                const SizedBox(width: 12),
                for (final (j, cell) in r.cells.indexed) ...[if (j > 0) const SizedBox(width: 5), tile(cell)],
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(r.value, style: TextStyle(fontSize: 14, color: c.text)),
                    const SizedBox(height: 2),
                    Text(r.sub, style: TextStyle(fontSize: 11, color: c.mute)),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Legend line: "▪ breakfast ▪ lunch …".
class ChartLegend extends StatelessWidget {
  const ChartLegend(this.items, {super.key, this.top = 14});
  final List<(Widget, String)> items;
  final double top;

  static Widget square(Color color, {double opacity = 1, bool round = false}) => Container(
    width: 8,
    height: 8,
    decoration: BoxDecoration(
      color: color.withValues(alpha: color.a * opacity),
      borderRadius: BorderRadius.circular(round ? 4 : 2),
    ),
  );

  static Widget bar(Color color, {bool dashed = false}) => SizedBox(
    width: 10,
    height: 2,
    child: dashed ? CustomPaint(painter: _DashPainter(color)) : ColoredBox(color: color),
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top),
    child: Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        for (final (marker, text) in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              marker,
              const SizedBox(width: 5),
              Text(text, style: TextStyle(fontSize: 11, color: context.c.mute)),
            ],
          ),
      ],
    ),
  );
}
