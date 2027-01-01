import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../utils/extensions/date_ext.dart';
import '../common/widgets/widgets.dart';
import 'widgets/day_view.dart';
import 'widgets/month_view.dart';
import 'widgets/week_view.dart';

enum Period { day, week, month }

/// The period of the Today tab; a widget opens the month.
final class PeriodNotifier extends Notifier<Period> {
  @override
  Period build() => Period.day;
  void show(Period p) => state = p;
}

final periodProvider = NotifierProvider<PeriodNotifier, Period>(PeriodNotifier.new);

/// Today tab: Day / Week / Month overview (docs/Filestructure.md §7).
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  Period get _period => ref.read(periodProvider);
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
    ref.watch(periodProvider);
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
            onChanged: ref.read(periodProvider.notifier).show,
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
    ref.read(periodProvider.notifier).show(Period.day);
  });
}
