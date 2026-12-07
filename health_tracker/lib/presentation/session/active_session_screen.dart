import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/exercises/domain/exercise_entity.dart';
import '../../core/sessions/domain/set_log_entity.dart';
import '../../core/sessions/state/active_session_provider.dart';
import '../../core/sessions/state/session_history_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../../utils/extensions/num_ext.dart';
import '../../utils/formatters/units.dart';
import '../common/widgets/widgets.dart';
import '../exercises/exercise_picker_screen.dart';
import 'session_summary_screen.dart';

/// Live session logger: one exercise at a time, big steppers, rest timer (F-WO-04).
class ActiveSessionScreen extends ConsumerStatefulWidget {
  const ActiveSessionScreen({super.key});

  @override
  ConsumerState<ActiveSessionScreen> createState() => _ActiveSessionScreenState();
}

class _ActiveSessionScreenState extends ConsumerState<ActiveSessionScreen> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final running = await ref.read(runningSessionProvider.future);
      final st = ref.read(activeSessionProvider);
      if (running != null && st.sessionId != running.id) {
        await ref.read(activeSessionProvider.notifier).resume(running.id!);
      }
    });
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      final end = ref.read(activeSessionProvider).restEndsAt;
      if (end != null && DateTime.now().isAfter(end)) {
        if (ref.read(settingsProvider).value?.restSound ?? true) HapticFeedback.heavyImpact();
        ref.read(activeSessionProvider.notifier).skipRest();
      }
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _log() async {
    try {
      final set = await ref.read(activeSessionProvider.notifier).logSet();
      if (set != null && set.isPr) {
        await HapticFeedback.mediumImpact();
        if (mounted) context.toast('New personal record · ${set.exerciseName}');
      }
    } catch (e) {
      if (mounted) context.toast(ExceptionMapper.message(e));
    }
  }

  Future<void> _finish() async {
    final ok = await confirm(context, title: 'Finish workout?', confirmLabel: 'Finish');
    if (!ok) return;
    final s = await ref.read(activeSessionProvider.notifier).finish();
    if (mounted) await Routes.replace(context, SessionSummaryScreen(id: s.id!, justFinished: true));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final u = ref.watch(unitsProvider);
    final st = ref.watch(activeSessionProvider);
    final n = ref.read(activeSessionProvider.notifier);
    final session = st.sessionId == null ? null : ref.watch(sessionByIdProvider(st.sessionId!)).value;
    final item = st.current;
    if (session == null) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final elapsed = DateTime.now().difference(session.startedAt);
    final done = item == null ? <SetLog>[] : session.sets.where((s) => s.exerciseId == item.exercise.id).toList();
    final t = item?.exercise.trackingType ?? TrackingType.repsWeight;
    final resting = st.restEndsAt != null;
    final restLeft = resting ? st.restEndsAt!.difference(DateTime.now()).inSeconds.clamp(0, 3600) : 0;

    return CalmScaffold(
      top: TopRow(
        left: TextLink(
          '···',
          size: 16,
          color: c.mute,
          onTap: () async {
            final a = await pickOne<String>(
              context,
              title: session.name,
              values: const ['add', 'discard'],
              label: (a) => a == 'add' ? 'Add exercise' : 'Discard workout',
            );
            if (!context.mounted) return;
            if (a == 'add') {
              final e = await Routes.push<Exercise>(context, const ExercisePickerScreen());
              if (e != null) await n.addExercise(e);
            } else if (a == 'discard' &&
                await confirm(
                  context,
                  title: 'Discard this workout?',
                  message: 'All logged sets are deleted.',
                  confirmLabel: 'Discard',
                  destructive: true,
                )) {
              await n.discard();
              if (context.mounted) Navigator.pop(context);
            }
          },
        ),
        center: Text('${session.name} · ${formatDuration(elapsed.inSeconds)}', style: AppText.small(c)),
        right: TextLink('Finish', size: 13, onTap: _finish),
      ),
      bottom: resting
          ? _RestBar(left: restLeft, total: st.restTotalSec, onSkip: n.skipRest, onAdd: () => n.addRest(30))
          : PillButton(
              item == null ? 'Add an exercise' : 'Log set ${done.length + 1}',
              busy: st.busy,
              onPressed: item == null
                  ? () async {
                      final e = await Routes.push<Exercise>(context, const ExercisePickerScreen());
                      if (e != null) await n.addExercise(e);
                    }
                  : _log,
            ),
      children: [
        if (item == null)
          const EmptyState('Empty workout. Add the exercises as you go.', top: 60)
        else ...[
          // Exercise switcher: ‹ name n/N ›
          Padding(
            padding: const EdgeInsets.only(top: 34),
            child: Row(
              children: [
                _Arrow('‹', st.index > 0 ? () => n.goTo(st.index - 1) : null),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _pickExercise(st, session.sets),
                    child: Column(
                      children: [
                        Text(
                          item.exercise.name,
                          style: AppText.heading(c).copyWith(fontSize: 20),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${st.index + 1} of ${st.items.length} · ${item.summary(weightUnit: u.w, weightOut: u.weightOut)}',
                          style: AppText.tiny(c),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                _Arrow('›', st.index < st.items.length - 1 ? () => n.goTo(st.index + 1) : null),
              ],
            ),
          ),
          // Set dots
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < (done.length > item.targetSets ? done.length : item.targetSets); i++)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < done.length ? (done[i].isPr ? c.amber : c.accent) : Colors.transparent,
                      border: Border.all(color: i < done.length ? Colors.transparent : c.line),
                    ),
                  ),
              ],
            ),
          ),
          ..._inputs(t, st, n, u, c),
          if (st.lastSets.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 22),
              child: Text(
                'Last time  ${st.lastSets.map((s) => s.compact).join(' · ')}',
                style: AppText.tiny(c),
                textAlign: TextAlign.center,
              ),
            ),
          if (done.isNotEmpty)
            Hairlines(
              top: 18,
              children: [
                for (final s in done.reversed)
                  ListRow(
                    title: 'Set ${s.setIndex + 1}',
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (s.isPr)
                          const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child: Tag('PR', tone: TagTone.amber),
                          ),
                        Text(
                          s.label(w: u.fmtWeight, unit: u.w, distanceUnit: item.exercise.unit),
                          style: AppText.body(c),
                        ),
                      ],
                    ),
                    onLongPress: () async {
                      if (await confirm(
                        context,
                        title: 'Delete set ${s.setIndex + 1}?',
                        confirmLabel: 'Delete',
                        destructive: true,
                      )) {
                        await n.deleteSet(s);
                      }
                    },
                  ),
              ],
            ),
        ],
      ],
    );
  }

  List<Widget> _inputs(TrackingType t, LoggerState st, ActiveSessionNotifier n, Units u, AppColors c) {
    Future<void> edit(String title, double initial, String unit, bool dec, void Function(double) set) async {
      final v = await promptNumber(context, title: title, initial: initial, unit: unit, decimal: dec);
      if (v != null) set(v);
    }

    switch (t) {
      case TrackingType.repsWeight:
        final step = u.weightStep;
        return [
          StepperValue(
            top: 26,
            value: u.fmtWeight(st.weight),
            unit: u.w,
            onMinus: () => n.setWeight(st.weight - u.weightIn(step)),
            onPlus: () => n.setWeight(st.weight + u.weightIn(step)),
            onTapValue: () => edit('Weight', u.weightOut(st.weight), u.w, true, (v) => n.setWeight(u.weightIn(v))),
          ),
          StepperValue(
            top: 14,
            value: '${st.reps}',
            unit: 'reps',
            onMinus: () => n.setReps(st.reps - 1),
            onPlus: () => n.setReps(st.reps + 1),
            onTapValue: () => edit('Reps', st.reps.toDouble(), 'reps', false, (v) => n.setReps(v.round())),
          ),
        ];
      case TrackingType.reps:
        return [
          StepperValue(
            top: 26,
            value: '${st.reps}',
            unit: 'reps',
            onMinus: () => n.setReps(st.reps - 1),
            onPlus: () => n.setReps(st.reps + 1),
            onTapValue: () => edit('Reps', st.reps.toDouble(), 'reps', false, (v) => n.setReps(v.round())),
          ),
        ];
      case TrackingType.time:
        return [
          StepperValue(
            top: 26,
            value: formatDuration(st.durationSec),
            unit: 'min:sec',
            onMinus: () => n.setDuration(st.durationSec - 15),
            onPlus: () => n.setDuration(st.durationSec + 15),
            onTapValue: () => edit('Seconds', st.durationSec.toDouble(), 'sec', false, (v) => n.setDuration(v.round())),
          ),
        ];
      case TrackingType.distance:
        return [
          StepperValue(
            top: 26,
            value: st.distance.trim,
            unit: st.current?.exercise.unit ?? 'km',
            onMinus: () => n.setDistance(st.distance - 0.5),
            onPlus: () => n.setDistance(st.distance + 0.5),
            onTapValue: () => edit('Distance', st.distance, st.current?.exercise.unit ?? 'km', true, n.setDistance),
          ),
          StepperValue(
            top: 14,
            value: formatDuration(st.durationSec),
            unit: 'time · optional',
            onMinus: () => n.setDuration(st.durationSec - 60),
            onPlus: () => n.setDuration(st.durationSec + 60),
            onTapValue: () => edit('Minutes', st.durationSec / 60, 'min', true, (v) => n.setDuration((v * 60).round())),
          ),
        ];
    }
  }

  Future<void> _pickExercise(LoggerState st, List<SetLog> sets) async {
    final i = await pickOne<int>(
      context,
      title: 'Exercises',
      values: [for (var i = 0; i < st.items.length; i++) i],
      label: (i) => st.items[i].exercise.name,
      subtitle: (i) {
        final d = sets.where((s) => s.exerciseId == st.items[i].exercise.id).length;
        return '$d / ${st.items[i].targetSets} sets';
      },
      selected: st.index,
    );
    if (i != null) await ref.read(activeSessionProvider.notifier).goTo(i);
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow(this.symbol, this.onTap);
  final String symbol;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: SizedBox(
      width: 40,
      height: 40,
      child: Center(
        child: Text(symbol, style: TextStyle(fontSize: 24, color: onTap == null ? context.c.line : context.c.mute)),
      ),
    ),
  );
}

class _RestBar extends StatelessWidget {
  const _RestBar({required this.left, required this.total, required this.onSkip, required this.onAdd});
  final int left;
  final int total;
  final VoidCallback onSkip;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HairlineProgress(total == 0 ? 0 : 1 - left / total, top: 0),
        const SizedBox(height: 14),
        Row(
          children: [
            Text('Rest', style: AppText.label(c)),
            const SizedBox(width: 10),
            Text(formatDuration(left), style: AppText.big(c).copyWith(fontSize: 28)),
            const Spacer(),
            TextLink('+30 s', size: 13, color: c.mute, onTap: onAdd),
            const SizedBox(width: 22),
            TextLink('Skip', size: 13, onTap: onSkip),
          ],
        ),
      ],
    );
  }
}
