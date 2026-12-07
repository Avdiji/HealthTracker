import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/exercises/domain/exercise_entity.dart';
import '../../core/sessions/state/active_session_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../core/workouts/domain/workout_entity.dart';
import '../../core/workouts/domain/workout_exercise_entity.dart';
import '../../core/workouts/state/workout_editor_provider.dart';
import '../../core/workouts/state/workout_provider.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../../utils/extensions/num_ext.dart';
import '../../utils/formatters/units.dart';
import '../common/widgets/widgets.dart';
import '../exercises/exercise_picker_screen.dart';
import '../session/active_session_screen.dart';

/// Workout template editor: ordered exercises with sets, reps, weight and rest (F-WO-02).
class WorkoutEditorScreen extends ConsumerStatefulWidget {
  const WorkoutEditorScreen({super.key, this.workout});
  final Workout? workout;

  @override
  ConsumerState<WorkoutEditorScreen> createState() => _WorkoutEditorScreenState();
}

class _WorkoutEditorScreenState extends ConsumerState<WorkoutEditorScreen> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.workout != null) Future.microtask(() => ref.read(workoutEditorProvider.notifier).load(widget.workout!));
  }

  Future<int?> _save({bool pop = true}) async {
    setState(() => _busy = true);
    try {
      final id = await ref.read(saveWorkoutProvider)(ref.read(workoutEditorProvider));
      if (pop && mounted) Navigator.pop(context);
      return id;
    } catch (e) {
      if (mounted) context.toast(ExceptionMapper.message(e));
      return null;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final u = ref.watch(unitsProvider);
    final w = ref.watch(workoutEditorProvider);
    final n = ref.read(workoutEditorProvider.notifier);
    final existing = widget.workout?.id != null;
    return CalmScaffold(
      top: TopRow(
        left: const CloseLink(),
        center: Text(existing ? 'Workout' : 'New workout'),
        right: existing ? TextLink('···', size: 16, onTap: () => _more(w)) : const SizedBox(width: 12),
      ),
      bottom: Row(
        children: [
          if (existing) ...[
            Expanded(
              child: OutlinePill(
                'Start',
                onPressed: () async {
                  final id = await _save(pop: false);
                  if (id == null || !context.mounted) return;
                  await ref
                      .read(activeSessionProvider.notifier)
                      .start(workout: ref.read(workoutEditorProvider).copyWith(id: id));
                  if (context.mounted) await Routes.replace(context, const ActiveSessionScreen());
                },
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: PillButton('Save', onPressed: w.name.trim().isEmpty ? null : () => _save(), busy: _busy),
          ),
        ],
      ),
      children: [
        GestureDetector(
          onTap: () async {
            final t = await promptText(context, title: 'Workout name', initial: w.name);
            if (t != null) n.rename(t.trim());
          },
          child: Padding(
            padding: const EdgeInsets.only(top: 30),
            child: Text(
              w.name.isEmpty ? 'Name this workout' : w.name,
              style: AppText.title(c).copyWith(color: w.name.isEmpty ? c.mute : c.text),
            ),
          ),
        ),
        GestureDetector(
          onTap: () async {
            final v = await promptNumber(
              context,
              title: 'Default rest',
              initial: w.defaultRestSec.toDouble(),
              unit: 'sec',
              decimal: false,
            );
            if (v != null && v >= 0) n.setDefaultRest(v.round());
          },
          child: SubText(
            '${w.exercises.length} exercises · ~${w.estimatedMinutes} min · rest ${formatDuration(w.defaultRestSec)}',
          ),
        ),
        SectionLabel('Exercises', trailing: TextLink('＋ Add', size: 13, onTap: () => _add(n))),
        Expanded(
          child: ReorderableListView(
            buildDefaultDragHandles: false,
            padding: const EdgeInsets.only(top: 6, bottom: 20),
            onReorderItem: n.reorder,
            children: [
              for (final (i, we) in w.exercises.indexed)
                ReorderableDelayedDragStartListener(
                  key: ValueKey('we-$i-${we.exercise.id}'),
                  index: i,
                  child: ListRow(
                    title: we.exercise.name,
                    subtitle: we.summary(weightUnit: u.w, weightOut: u.weightOut),
                    trailingText: '≡',
                    onTap: () => _edit(i, we, n, u),
                  ),
                ),
            ],
          ),
        ),
        if (w.exercises.isEmpty) const EmptyState('Add exercises from your library. Long-press to reorder.', top: 0),
      ],
    );
  }

  Future<void> _add(WorkoutEditorNotifier n) async {
    final e = await Routes.push<Exercise>(context, const ExercisePickerScreen());
    if (e != null) n.add(e);
  }

  Future<void> _more(Workout w) async {
    final a = await pickOne<String>(
      context,
      title: w.name,
      values: const ['dup', 'del'],
      label: (a) => a == 'dup' ? 'Duplicate' : 'Delete',
    );
    if (!mounted) return;
    if (a == 'dup') {
      await ref.read(duplicateWorkoutProvider)(w);
      if (mounted) Navigator.pop(context);
    } else if (a == 'del') {
      if (await confirm(
        context,
        title: 'Delete ${w.name}?',
        message: 'Logged sessions stay.',
        confirmLabel: 'Delete',
        destructive: true,
      )) {
        await ref.read(deleteWorkoutProvider)(w.id!);
        if (mounted) Navigator.pop(context);
      }
    }
  }

  Future<void> _edit(int i, WorkoutExercise we, WorkoutEditorNotifier n, Units u) async {
    await showCalmSheet<void>(
      context,
      builder: (_) => _TargetSheet(we: we, units: u, onSave: (x) => n.replaceAt(i, x), onRemove: () => n.removeAt(i)),
    );
  }
}

class _TargetSheet extends StatefulWidget {
  const _TargetSheet({required this.we, required this.units, required this.onSave, required this.onRemove});
  final WorkoutExercise we;
  final Units units;
  final ValueChanged<WorkoutExercise> onSave;
  final VoidCallback onRemove;

  @override
  State<_TargetSheet> createState() => _TargetSheetState();
}

class _TargetSheetState extends State<_TargetSheet> {
  late WorkoutExercise _x = widget.we;
  late final _value = TextEditingController(text: _initialValue());
  late final _weight = TextEditingController(
    text: _x.targetWeight == null ? '' : widget.units.weightOut(_x.targetWeight!).trim,
  );
  late final _rest = TextEditingController(text: _x.restSec?.toString() ?? '');

  TrackingType get _t => _x.exercise.trackingType;

  String _initialValue() => switch (_t) {
    TrackingType.repsWeight || TrackingType.reps => _x.targetReps?.toString() ?? '',
    TrackingType.time => _x.targetDurationSec?.toString() ?? '',
    TrackingType.distance => _x.targetDistance?.trim ?? '',
  };

  @override
  void dispose() {
    _value.dispose();
    _weight.dispose();
    _rest.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final u = widget.units;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(_x.exercise.name, style: AppText.heading(c)),
        StepperValue(
          top: 16,
          value: '${_x.targetSets}',
          unit: 'sets',
          onMinus: () => setState(() => _x = _x.copyWith(targetSets: (_x.targetSets - 1).clamp(1, 20))),
          onPlus: () => setState(() => _x = _x.copyWith(targetSets: (_x.targetSets + 1).clamp(1, 20))),
        ),
        const SizedBox(height: 10),
        FieldInput(
          label: switch (_t) {
            TrackingType.repsWeight || TrackingType.reps => 'Reps',
            TrackingType.time => 'Duration',
            TrackingType.distance => 'Distance',
          },
          controller: _value,
          number: true,
          decimal: _t == TrackingType.distance,
          unit: switch (_t) {
            TrackingType.time => 'sec',
            TrackingType.distance => _x.exercise.unit,
            _ => null,
          },
        ),
        if (_t == TrackingType.repsWeight)
          FieldInput(label: 'Weight · optional', controller: _weight, number: true, unit: u.w),
        FieldInput(
          label: 'Rest · optional',
          controller: _rest,
          number: true,
          decimal: false,
          unit: 'sec',
          hint: 'workout default',
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            TextLink(
              'Remove',
              color: c.warn,
              onTap: () {
                widget.onRemove();
                Navigator.pop(context);
              },
            ),
            const Spacer(),
            SizedBox(
              width: 160,
              child: PillButton(
                'Done',
                height: 44,
                onPressed: () {
                  final v = parseNum(_value.text);
                  final wt = parseNum(_weight.text);
                  final r = parseNum(_rest.text);
                  widget.onSave(
                    WorkoutExercise(
                      exercise: _x.exercise,
                      targetSets: _x.targetSets,
                      targetReps: _t == TrackingType.repsWeight || _t == TrackingType.reps ? v?.round() : null,
                      targetWeight: _t == TrackingType.repsWeight && wt != null ? u.weightIn(wt) : null,
                      targetDurationSec: _t == TrackingType.time ? v?.round() : null,
                      targetDistance: _t == TrackingType.distance ? v : null,
                      restSec: r?.round(),
                    ),
                  );
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
