import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/exercises/domain/exercise_entity.dart';
import '../../core/sessions/data/session_repo_impl.dart';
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

/// Live session logger: one exercise at a time, big steppers. No clock, no rest timer (F-WO-04).
class ActiveSessionScreen extends ConsumerStatefulWidget {
  const ActiveSessionScreen({super.key});

  @override
  ConsumerState<ActiveSessionScreen> createState() => _ActiveSessionScreenState();
}

class _ActiveSessionScreenState extends ConsumerState<ActiveSessionScreen> {
  /// Ended here, so this screen closes itself.
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      // Not through the stream of the start page: it is paused while this screen covers it, and when a widget opens the
      // app right here it may not have delivered anything yet.
      final running = await ref.read(sessionRepoProvider).getRunning();
      if (!mounted) return;
      final st = ref.read(activeSessionProvider);
      if (running != null && st.sessionId != running.id) {
        await ref.read(activeSessionProvider.notifier).resume(running.id!);
      }
    });
  }

  Future<void> _log() async {
    try {
      final set = await ref.read(activeSessionProvider.notifier).logSet();
      if (set != null && set.isPr) {
        await HapticFeedback.mediumImpact();
        if (mounted) context.toast(l10n.newRecordToast(set.exerciseName));
      }
    } catch (e) {
      if (mounted) context.toast(ExceptionMapper.message(e));
    }
  }

  /// The widget ended the workout while this screen was open.
  void _onSession(int? before, int? now) {
    if (before == null || now != null || _leaving || !mounted) return;
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    Navigator.of(context).popUntil((r) => r == route);
    Routes.replace<void>(context, SessionSummaryScreen(id: before, justFinished: true));
  }

  Future<void> _finish() async {
    final ok = await confirm(context, title: l10n.finishWorkoutQ, confirmLabel: l10n.finish);
    if (!ok) return;
    _leaving = true;
    final s = await ref.read(activeSessionProvider.notifier).finish();
    if (mounted) await Routes.replace(context, SessionSummaryScreen(id: s.id!, justFinished: true));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final u = ref.watch(unitsProvider);
    final st = ref.watch(activeSessionProvider);
    ref.listen<int?>(activeSessionProvider.select((s) => s.sessionId), _onSession);
    final n = ref.read(activeSessionProvider.notifier);
    final session = st.sessionId == null ? null : ref.watch(sessionByIdProvider(st.sessionId!)).value;
    final item = st.current;
    if (session == null) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final done = item == null ? <SetLog>[] : session.sets.where((s) => s.exerciseId == item.exercise.id).toList();
    final t = item?.exercise.trackingType ?? TrackingType.repsWeight;

    return CalmScaffold(
      top: TopRow(
        left: TextLink(
          '···',
          size: 16,
          color: c.mute,
          onTap: () async {
            final a = await pickOne<String>(
              context,
              title: session.displayName,
              values: const ['add', 'discard'],
              danger: 'discard',
              label: (a) => a == 'add' ? l10n.addExercise : l10n.discardWorkout,
            );
            if (!context.mounted) return;
            if (a == 'add') {
              final e = await Routes.push<Exercise>(context, const ExercisePickerScreen());
              if (e != null) await n.addExercise(e);
            } else if (a == 'discard' &&
                await confirmDelete(
                  context,
                  session.displayName,
                  title: l10n.discardWorkoutQ,
                  message: l10n.allSetsDeleted,
                  verb: l10n.discard,
                )) {
              _leaving = true;
              await n.discard();
              if (context.mounted) Navigator.pop(context);
            }
          },
        ),
        center: Text(session.displayName, style: AppText.small(c)),
        right: TextLink(l10n.finish, size: 13, onTap: _finish),
      ),
      bottom: PillButton(
        item == null ? l10n.addAnExercise : l10n.logSet('${done.length + 1}'),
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
          EmptyState(l10n.emptyWorkout, top: 60)
        else ...[
          // Exercise switcher: ‹ name n/N ›
          Padding(
            padding: const EdgeInsets.only(top: 34),
            child: Row(
              children: [
                ArrowButton('‹', onTap: st.index > 0 ? () => n.goTo(st.index - 1) : null),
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
                          '${l10n.positionOf('${st.index + 1}', '${st.items.length}')} · ${item.summary(u)}',
                          style: AppText.tiny(c),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                ArrowButton('›', onTap: st.index < st.items.length - 1 ? () => n.goTo(st.index + 1) : null),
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
          if (st.newTarget)
            Padding(
              padding: const EdgeInsets.only(top: 22),
              child: Text(
                l10n.newTarget(item.summary(u)),
                style: AppText.tiny(c).copyWith(color: c.accent),
                textAlign: TextAlign.center,
              ),
            ),
          if (st.lastSets.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: st.newTarget ? 6 : 22),
              child: Text(
                l10n.lastTime(st.lastSets.map((s) => s.compact).join(' · ')),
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
                    title: l10n.setNumber('${s.setIndex + 1}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (s.isPr)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Tag(l10n.prTag, tone: TagTone.amber),
                          ),
                        Text(
                          s.label(w: u.fmtWeight, unit: u.w, distanceUnit: item.exercise.unitLabel),
                          style: AppText.body(c),
                        ),
                      ],
                    ),
                    onDelete: () async {
                      if (await confirmDelete(context, l10n.setNumberInline('${s.setIndex + 1}'))) await n.deleteSet(s);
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
            onTapValue: () => edit(l10n.weight, u.weightOut(st.weight), u.w, true, (v) => n.setWeight(u.weightIn(v))),
          ),
          StepperValue(
            top: 14,
            value: '${st.reps}',
            unit: l10n.repsUnit,
            onMinus: () => n.setReps(st.reps - 1),
            onPlus: () => n.setReps(st.reps + 1),
            onTapValue: () => edit(l10n.reps, st.reps.toDouble(), l10n.repsUnit, false, (v) => n.setReps(v.round())),
          ),
        ];
      case TrackingType.reps:
        return [
          StepperValue(
            top: 26,
            value: '${st.reps}',
            unit: l10n.repsUnit,
            onMinus: () => n.setReps(st.reps - 1),
            onPlus: () => n.setReps(st.reps + 1),
            onTapValue: () => edit(l10n.reps, st.reps.toDouble(), l10n.repsUnit, false, (v) => n.setReps(v.round())),
          ),
        ];
      case TrackingType.time:
        return [
          StepperValue(
            top: 26,
            value: formatDuration(st.durationSec),
            unit: l10n.minSec,
            onMinus: () => n.setDuration(st.durationSec - 15),
            onPlus: () => n.setDuration(st.durationSec + 15),
            onTapValue: () =>
                edit(l10n.seconds, st.durationSec.toDouble(), l10n.secUnit, false, (v) => n.setDuration(v.round())),
          ),
        ];
      case TrackingType.distance:
        return [
          StepperValue(
            top: 26,
            value: st.distance.trim,
            unit: st.current?.exercise.unitLabel ?? l10n.unitKm,
            onMinus: () => n.setDistance(st.distance - 0.5),
            onPlus: () => n.setDistance(st.distance + 0.5),
            onTapValue: () =>
                edit(l10n.distance, st.distance, st.current?.exercise.unitLabel ?? l10n.unitKm, true, n.setDistance),
          ),
          StepperValue(
            top: 14,
            value: formatDuration(st.durationSec),
            unit: l10n.timeOptional,
            onMinus: () => n.setDuration(st.durationSec - 60),
            onPlus: () => n.setDuration(st.durationSec + 60),
            onTapValue: () =>
                edit(l10n.minutes, st.durationSec / 60, 'min', true, (v) => n.setDuration((v * 60).round())),
          ),
        ];
    }
  }

  Future<void> _pickExercise(LoggerState st, List<SetLog> sets) async {
    final i = await pickOne<int>(
      context,
      title: l10n.exercises,
      values: [for (var i = 0; i < st.items.length; i++) i],
      label: (i) => st.items[i].exercise.name,
      subtitle: (i) {
        final d = sets.where((s) => s.exerciseId == st.items[i].exercise.id).length;
        return l10n.setsProgress('$d', '${st.items[i].targetSets}');
      },
      selected: st.index,
    );
    if (i != null) await ref.read(activeSessionProvider.notifier).goTo(i);
  }
}
