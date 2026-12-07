import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/theme.dart';
import '../../core/plans/domain/plan_day_entity.dart';
import '../../core/plans/domain/plan_entity.dart';
import '../../core/plans/state/plan_provider.dart';
import '../../core/workouts/domain/workout_entity.dart';
import '../../core/workouts/state/workout_provider.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../../utils/extensions/date_ext.dart';
import '../common/widgets/widgets.dart';

/// Plan editor: name, start, weeks and a workout per weekday (F-WO-03).
class PlanEditorScreen extends ConsumerStatefulWidget {
  const PlanEditorScreen({super.key, this.plan});
  final Plan? plan;

  @override
  ConsumerState<PlanEditorScreen> createState() => _PlanEditorScreenState();
}

class _PlanEditorScreenState extends ConsumerState<PlanEditorScreen> {
  late Plan _p = widget.plan ?? Plan(name: '', startDate: Days.today.weekStart, isActive: true);
  bool _busy = false;

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final id = await ref.read(savePlanProvider)(_p);
      if (_p.isActive) await ref.read(setActivePlanProvider)(id);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) context.toast(ExceptionMapper.message(e));
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final workouts = ref.watch(workoutsProvider).value ?? const <Workout>[];
    final editing = widget.plan?.id != null;
    return CalmScaffold(
      scroll: true,
      top: TopRow(
        left: const CloseLink(),
        center: Text(editing ? 'Edit plan' : 'New plan'),
        right: editing
            ? TextLink(
                'Delete',
                size: 13,
                onTap: () async {
                  if (await confirm(
                    context,
                    title: 'Delete ${_p.name}?',
                    message: 'Logged sessions stay.',
                    confirmLabel: 'Delete',
                    destructive: true,
                  )) {
                    await ref.read(deletePlanProvider)(_p.id!);
                    if (context.mounted) Navigator.pop(context);
                  }
                },
              )
            : const SizedBox(width: 12),
      ),
      bottom: PillButton('Save plan', onPressed: _p.name.trim().isEmpty || _p.days.isEmpty ? null : _save, busy: _busy),
      children: [
        GestureDetector(
          onTap: () async {
            final t = await promptText(context, title: 'Plan name', initial: _p.name);
            if (t != null) setState(() => _p = _p.copyWith(name: t.trim()));
          },
          child: Padding(
            padding: const EdgeInsets.only(top: 30),
            child: Text(
              _p.name.isEmpty ? 'Name this plan' : _p.name,
              style: AppText.title(c).copyWith(color: _p.name.isEmpty ? c.mute : c.text),
            ),
          ),
        ),
        const SizedBox(height: 12),
        FieldRow(
          label: 'Goal · optional',
          value: _p.goal.isEmpty ? '–' : _p.goal,
          muted: _p.goal.isEmpty,
          onTap: () async {
            final t = await promptText(context, title: 'Goal', initial: _p.goal, hint: 'Strength, 3 × per week');
            if (t != null) setState(() => _p = _p.copyWith(goal: t.trim()));
          },
        ),
        FieldRow(
          label: 'Starts',
          value: DateFmt.full(_p.startDate),
          onTap: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: _p.startDate,
              firstDate: DateTime(2020),
              lastDate: DateTime(2100),
            );
            if (d != null) setState(() => _p = _p.copyWith(startDate: d));
          },
        ),
        FieldRow(
          label: 'Length',
          value: '${_p.weeks}',
          unit: 'weeks',
          onTap: () async {
            final v = await promptNumber(
              context,
              title: 'Weeks',
              initial: _p.weeks.toDouble(),
              unit: 'weeks',
              decimal: false,
            );
            if (v != null && v >= 1) setState(() => _p = _p.copyWith(weeks: v.round()));
          },
        ),
        ListRow(
          title: 'Active plan',
          subtitle: 'Shows on Today and in the week overview',
          trailing: CalmSwitch(
            value: _p.isActive,
            onChanged: (v) => setState(() => _p = _p.copyWith(isActive: v)),
          ),
        ),
        const SectionLabel('Week'),
        Hairlines(top: 6, children: [for (var wd = 1; wd <= 7; wd++) _dayRow(wd, workouts)]),
        if (workouts.isEmpty) const EmptyState('Create a workout template first (Train → Workouts).', top: 12),
      ],
    );
  }

  Widget _dayRow(int wd, List<Workout> workouts) {
    final day = _p.days.where((d) => d.weekday == wd).firstOrNull;
    return ListRow(
      title: DateFmt.weekdayLong(wd),
      subtitle: day == null
          ? 'rest'
          : '${day.workout.name}${day.timeOfDay == null ? '' : ' · ${DateFmt.minutesOfDay(day.timeOfDay!)}'}',
      muted: day == null,
      trailingText: day == null ? '＋' : null,
      trailingAccent: true,
      onTap: () async {
        final w = await pickOne<Workout?>(
          context,
          title: DateFmt.weekdayLong(wd),
          values: [null, ...workouts],
          label: (w) => w?.name ?? 'Rest day',
          selected: day?.workout,
        );
        if (!mounted) return;
        final rest = [..._p.days.where((d) => d.weekday != wd)];
        if (w == null) {
          setState(() => _p = _p.copyWith(days: rest));
          return;
        }
        final t = await showTimePicker(
          context: context,
          initialTime: day?.timeOfDay == null
              ? const TimeOfDay(hour: 17, minute: 30)
              : TimeOfDay(hour: day!.timeOfDay! ~/ 60, minute: day.timeOfDay! % 60),
          helpText: 'Time · optional',
        );
        setState(() {
          _p = _p.copyWith(
            days: [...rest, PlanDay(weekday: wd, workout: w, timeOfDay: t == null ? null : t.hour * 60 + t.minute)]
              ..sort((a, b) => a.weekday.compareTo(b.weekday)),
          );
        });
      },
    );
  }
}
