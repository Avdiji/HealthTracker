import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/theme.dart';
import '../../core/schedule/domain/schedule_usecases.dart';
import '../../core/schedule/domain/workout_plan_entity.dart';
import '../../core/schedule/state/schedule_provider.dart';
import '../../core/workouts/state/workout_provider.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../../utils/extensions/date_ext.dart';
import '../common/widgets/widgets.dart';

enum PlanMode { off, weekdays, interval, order }

/// When a workout is planned (F-WO-10, F-WO-11). Saves nothing: pops with the plan in a record, because "off" is null.
class PlanScreen extends ConsumerStatefulWidget {
  const PlanScreen({super.key, required this.title, this.plan, this.workout, this.modes = PlanMode.values});
  final String title;
  final WorkoutPlan? plan;

  /// The workout being planned, to put it into the order; its id is null while it is new. Null for a proposal.
  final OrderSlot? workout;
  final List<PlanMode> modes;

  @override
  ConsumerState<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends ConsumerState<PlanScreen> {
  final _today = Days.today;

  late PlanMode _mode = switch (widget.plan) {
    null => PlanMode.off,
    WeekdaysPlan() => PlanMode.weekdays,
    IntervalPlan() => PlanMode.interval,
    WorkoutOrder() => PlanMode.order,
  };
  late Set<int> _days = switch (widget.plan) {
    WeekdaysPlan(:final days) => days,
    _ => {},
  };
  late IntervalPlan _interval = switch (widget.plan) {
    final IntervalPlan p => p,
    _ => IntervalPlan(every: 2, start: _today),
  };
  late WorkoutOrder? _order = switch (widget.plan) {
    final WorkoutOrder o => o,
    _ => null,
  };

  /// The order there is, with this workout at its end.
  Future<WorkoutOrder> _joined() async {
    // Waits for it: taking "not loaded yet" for "no order" would replace the one there is.
    final now = (await ref.read(scheduleProvider.future)).currentOrder(_today);
    return now == null
        ? WorkoutOrder(slots: [?widget.workout], nextDay: _today)
        : now.copyWith(slots: [...now.slots, ?widget.workout]);
  }

  Future<void> _setMode(PlanMode m) async {
    if (m == PlanMode.order && _order == null) {
      final joined = await _joined();
      if (!mounted) return;
      _order ??= joined;
    }
    setState(() => _mode = m);
  }

  void _done() {
    final plan = switch (_mode) {
      PlanMode.off => null,
      PlanMode.weekdays => WeekdaysPlan(days: _days, since: _today),
      PlanMode.interval => _interval,
      PlanMode.order => _order,
    };
    try {
      checkPlan(plan);
    } catch (e) {
      return context.toast(ExceptionMapper.message(e));
    }
    Navigator.pop(context, (plan,));
  }

  Future<DateTime?> _pickDay(DateTime now) => showDatePicker(
    context: context,
    initialDate: now.isBefore(_today) ? _today : now,
    firstDate: _today,
    lastDate: _today.addDays(365),
  );

  @override
  Widget build(BuildContext context) {
    ref.watch(scheduleProvider); // kept loaded while the screen is open
    final header = [
      ScreenTitle(widget.title.isEmpty ? l10n.newWorkout : widget.title, top: 24, size: 24),
      if (widget.modes.length > 1)
        Padding(
          padding: const EdgeInsets.only(top: 18),
          child: Seg<PlanMode>(
            values: widget.modes,
            selected: _mode,
            label: (m) => switch (m) {
              PlanMode.off => l10n.off,
              PlanMode.weekdays => l10n.planWeekdays,
              PlanMode.interval => l10n.planInterval,
              PlanMode.order => l10n.planOrder,
            },
            onChanged: _setMode,
          ),
        ),
      SubText(switch (_mode) {
        PlanMode.off => l10n.planOffHint,
        PlanMode.weekdays => l10n.planWeekdaysHint,
        PlanMode.interval => l10n.planIntervalHint,
        PlanMode.order => l10n.planOrderHint,
      }, top: 14),
    ];
    return CalmScaffold(
      scroll: false,
      top: TopRow(
        left: const CloseLink(),
        center: Text(l10n.plan, style: AppText.small(context.c)),
        right: const SizedBox(width: 12),
      ),
      bottom: PillButton(l10n.done, onPressed: _done),
      children: [
        Expanded(
          child: _mode == PlanMode.order
              ? _orderList(_order!, header)
              : ListView(
                  children: [
                    ...header,
                    if (_mode == PlanMode.weekdays)
                      Padding(
                        padding: const EdgeInsets.only(top: 26),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            for (final (i, name) in DateFmt.weekdays.indexed)
                              _DayToggle(
                                name,
                                on: _days.contains(i + 1),
                                onTap: () => setState(
                                  () => _days = _days.contains(i + 1) ? ({..._days}..remove(i + 1)) : {..._days, i + 1},
                                ),
                              ),
                          ],
                        ),
                      ),
                    if (_mode == PlanMode.interval) ...[
                      SectionLabel(l10n.everyDays(_interval.every)),
                      StepperValue(
                        value: '${_interval.every}',
                        unit: l10n.daysUnit(_interval.every),
                        onMinus: () => _every(-1),
                        onPlus: () => _every(1),
                      ),
                      FieldRow(
                        top: 18,
                        label: l10n.planFirstDay,
                        value: DateFmt.dayLong(_interval.start),
                        onTap: () async {
                          final d = await _pickDay(_interval.start);
                          if (d != null) setState(() => _interval = IntervalPlan(every: _interval.every, start: d));
                        },
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  void _every(int d) => setState(
    () => _interval = IntervalPlan(every: (_interval.every + d).clamp(1, IntervalPlan.maxDays), start: _interval.start),
  );

  Widget _orderList(WorkoutOrder o, List<Widget> header) {
    final c = context.c;
    return ReorderableListView(
      buildDefaultDragHandles: false,
      padding: const EdgeInsets.only(bottom: 20),
      onReorderItem: (from, to) => setState(() => _order = o.reorder(from, to)),
      proxyDecorator: (child, _, _) => Material(color: c.bg, child: child),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...header,
          if (o.slots.isNotEmpty)
            FieldRow(
              top: 10,
              label: l10n.planNextOn(o.nextSlot.label),
              value: DateFmt.dayLong(o.nextDay),
              onTap: () async {
                final d = await _pickDay(o.nextDay);
                if (d != null) setState(() => _order = o.copyWith(nextDay: d));
              },
            ),
        ],
      ),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AddRow(l10n.addWorkout, topBorder: o.slots.isEmpty, onTap: () => _addWorkout(o)),
          AddRow(l10n.addRestDay, onTap: () => _add(o, const OrderSlot.rest())),
        ],
      ),
      children: [
        for (final (i, s) in o.slots.indexed)
          ReorderableDelayedDragStartListener(
            key: ValueKey((i, s.workoutId, s.isRest)),
            index: i,
            child: ListRow(
              leading: ReorderableDragStartListener(
                index: i,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text('⋮⋮', style: AppText.small(c)),
                ),
              ),
              title: s.label,
              muted: s.isRest,
              // While one waits, the days of the others are open.
              trailingText: o.nextDay.isBefore(_today) && i != o.next
                  ? null
                  : DateFmt.dayLong(o.nextDay.addDays((i - o.next) % o.slots.length)),
              trailingAccent: i == o.next,
              onTap: () => setState(() => _order = o.copyWith(next: i)),
              onDelete: () => setState(() => _order = o.removeAt(i)),
            ),
          ),
      ],
    );
  }

  void _add(WorkoutOrder o, OrderSlot s) => setState(() => _order = o.copyWith(slots: [...o.slots, s]));

  Future<void> _addWorkout(WorkoutOrder o) async {
    final workouts = await ref.read(workoutsProvider.future);
    final plans = ref.read(scheduleProvider).value?.plans ?? const {};
    if (!mounted) return;
    final s = await pickOne<OrderSlot>(
      context,
      title: l10n.addWorkout,
      values: [
        if (widget.workout case final w? when w.workoutId == null) w,
        for (final w in workouts) OrderSlot(workoutId: w.id, name: w.name),
      ],
      label: (s) => s.label,
      // Its own plan, which the order replaces.
      subtitle: (s) => plans[s.workoutId] == null ? null : planSummary(plans[s.workoutId]),
    );
    if (s != null && mounted) _add(_order ?? o, s);
  }
}

/// Round weekday switch: "Mon".
class _DayToggle extends StatelessWidget {
  const _DayToggle(this.label, {required this.on, required this.onTap});
  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      selected: on,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? c.accent : null,
            shape: BoxShape.circle,
            border: Border.all(color: on ? c.accent : c.line, width: 1.5),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: on ? c.bg : c.text,
              fontWeight: on ? FontWeight.w500 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
