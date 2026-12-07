import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/theme.dart';
import '../../utils/extensions/date_ext.dart';
import '../common/widgets/widgets.dart';
import 'widgets/day_view.dart';
import 'widgets/month_view.dart';
import 'widgets/week_view.dart';

enum Period { day, week, month }

/// Today tab: Day / Week / Month overview (docs/Filestructure.md §7).
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  Period _period = Period.day;
  DateTime _anchor = Days.today;

  String get _label => switch (_period) {
    Period.day => _anchor.isToday ? DateFmt.dayLong(_anchor) : DateFmt.dayLong(_anchor),
    Period.week => DateFmt.range(_anchor.weekStart, _anchor.weekStart.addDays(6)),
    Period.month =>
      _anchor.year == Days.today.year ? DateFmt.month(_anchor) : '${DateFmt.month(_anchor)} ${_anchor.year}',
  };

  void _shift(int dir) => setState(() {
    _anchor = switch (_period) {
      Period.day => _anchor.addDays(dir),
      Period.week => _anchor.addDays(7 * dir),
      Period.month => DateTime(_anchor.year, _anchor.month + dir),
    };
  });

  bool get _atPresent => switch (_period) {
    Period.day => _anchor.isToday,
    Period.week => _anchor.weekStart.isSameDay(Days.today.weekStart),
    Period.month => _anchor.year == Days.today.year && _anchor.month == Days.today.month,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      // Swipe left / right to move through days, weeks or months.
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v > 300) _shift(-1);
        if (v < -300 && !_atPresent) _shift(1);
      },
      child: CalmScaffold(
        embedded: true,
        scroll: _period != Period.day,
        top: TopRow(
          left: GestureDetector(
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _anchor,
                firstDate: DateTime(2020),
                lastDate: Days.today,
              );
              if (d != null) setState(() => _anchor = d);
            },
            onLongPress: () => setState(() => _anchor = Days.today),
            child: Row(
              children: [
                Text(_label, style: AppText.small(c)),
                if (!_atPresent)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _anchor = Days.today),
                      child: Text('· now', style: AppText.small(c).copyWith(color: c.accent)),
                    ),
                  ),
              ],
            ),
          ),
          right: Seg<Period>(
            values: Period.values,
            selected: _period,
            label: (p) => switch (p) {
              Period.day => 'Day',
              Period.week => 'Week',
              Period.month => 'Month',
            },
            onChanged: (p) => setState(() => _period = p),
          ),
        ),
        children: switch (_period) {
          Period.day => [Expanded(child: DayView(day: _anchor))],
          Period.week => [WeekView(anchor: _anchor, onOpenDay: _openDay)],
          Period.month => [MonthView(anchor: _anchor, onOpenDay: _openDay)],
        },
      ),
    );
  }

  void _openDay(DateTime d) => setState(() {
    _anchor = d;
    _period = Period.day;
  });
}
