import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
    return PeriodSwipe(
      atPresent: _atPresent,
      onShift: _shift,
      child: CalmScaffold(
        embedded: true,
        scroll: _period != Period.day,
        top: TopRow(
          left: PeriodLabel(
            _label,
            date: _anchor,
            atPresent: _atPresent,
            onChanged: (d) => setState(() => _anchor = d),
          ),
          right: Seg<Period>(
            values: Period.values,
            selected: _period,
            label: (p) => switch (p) {
              Period.day => l10n.day,
              Period.week => l10n.week,
              Period.month => l10n.month,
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
