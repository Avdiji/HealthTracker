import 'dart:convert';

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
import '../exercises/exercise_editor_screen.dart';
import '../exercises/exercise_picker_screen.dart';
import '../session/active_session_screen.dart';

/// Workout editor: name, notes and ordered exercises with target sets, reps and weight (F-WO-02).
class WorkoutEditorScreen extends ConsumerStatefulWidget {
  const WorkoutEditorScreen({super.key, this.workout});
  final Workout? workout;

  @override
  ConsumerState<WorkoutEditorScreen> createState() => _WorkoutEditorScreenState();
}

class _WorkoutEditorScreenState extends ConsumerState<WorkoutEditorScreen> {
  bool _busy = false;
  late final _name = TextEditingController(text: widget.workout?.name ?? '');
  late final _notes = TextEditingController(text: widget.workout?.notes ?? '');

  /// Fingerprint of the last saved state, to ask before discarding edits.
  late final String _clean = _fingerprint(widget.workout ?? const Workout(name: ''));

  static String _fingerprint(Workout w) => jsonEncode({...w.toJson(), 'notes': w.notes});

  @override
  void initState() {
    super.initState();
    if (widget.workout != null) Future.microtask(() => ref.read(workoutEditorProvider.notifier).load(widget.workout!));
  }

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    super.dispose();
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

  Future<void> _confirmDiscard() async {
    if (await confirm(
          context,
          title: 'Discard changes?',
          message: 'Your edits to this workout are not saved.',
          confirmLabel: 'Discard',
          cancelLabel: 'Keep editing',
          destructive: true,
        ) &&
        mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final u = ref.watch(unitsProvider);
    final w = ref.watch(workoutEditorProvider);
    final n = ref.read(workoutEditorProvider.notifier);
    final existing = widget.workout?.id != null;
    final dirty = _fingerprint(w) != _clean;
    return PopScope(
      canPop: !dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: CalmScaffold(
        scroll: false,
        top: TopRow(
          left: const CloseLink(),
          center: Text(existing ? 'Workout' : 'New workout', style: AppText.small(c)),
          right: existing ? TextLink('Duplicate', size: 13, onTap: () => _duplicate(w)) : const SizedBox(width: 12),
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
          Expanded(
            child: ReorderableListView(
              buildDefaultDragHandles: false,
              padding: const EdgeInsets.only(bottom: 20),
              onReorderItem: n.reorder,
              proxyDecorator: (child, _, _) => Material(color: c.bg, child: child),
              header: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 30),
                    child: TextField(
                      controller: _name,
                      autofocus: widget.workout == null,
                      onChanged: n.rename,
                      minLines: 1,
                      maxLines: 3,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.done,
                      textCapitalization: TextCapitalization.sentences,
                      style: AppText.title(c),
                      decoration: InputDecoration.collapsed(
                        hintText: 'Name this workout',
                        hintStyle: AppText.title(c).copyWith(color: c.mute),
                      ),
                    ),
                  ),
                  SubText('${w.exercises.length} exercises · ${w.totalSets} sets'),
                  FieldInput(
                    label: 'Notes · optional',
                    controller: _notes,
                    hint: 'Warm-up, cues, focus …',
                    maxLines: 4,
                    onChanged: n.setNotes,
                  ),
                  const SectionLabel('Exercises'),
                  const SizedBox(height: 6),
                ],
              ),
              footer: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ListRow(
                    title: '＋ Add exercise',
                    titleWidget: Text('＋ Add exercise', style: AppText.link(c).copyWith(fontWeight: FontWeight.w400)),
                    topBorder: w.exercises.isEmpty,
                    onTap: () => _add(n),
                  ),
                  if (w.exercises.isEmpty)
                    const EmptyState('Add exercises from your library. Drag ⋮⋮ to reorder.', top: 16),
                  if (existing)
                    Padding(
                      padding: const EdgeInsets.only(top: 30),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: TextLink('Delete workout', size: 13, color: c.warn, onTap: () => _delete(w)),
                      ),
                    ),
                ],
              ),
              children: [
                for (final (i, we) in w.exercises.indexed)
                  ReorderableDelayedDragStartListener(
                    key: ValueKey('we-$i-${we.exercise.id}'),
                    index: i,
                    child: ListRow(
                      topBorder: i == 0,
                      leading: ReorderableDragStartListener(
                        index: i,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Text('⋮⋮', style: AppText.small(c)),
                        ),
                      ),
                      title: we.exercise.name,
                      subtitle: we.summary(weightUnit: u.w, weightOut: u.weightOut),
                      trailingText: '›',
                      onTap: () => _edit(i, we, n, u),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _add(WorkoutEditorNotifier n) async {
    final e = await Routes.push<Exercise>(context, const ExercisePickerScreen());
    if (e != null) n.add(e);
  }

  Future<void> _duplicate(Workout w) async {
    await ref.read(duplicateWorkoutProvider)(w);
    if (!mounted) return;
    context.toast('Saved a copy of ${w.name}');
    Navigator.pop(context);
  }

  Future<void> _delete(Workout w) async {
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

  Future<void> _edit(int i, WorkoutExercise we, WorkoutEditorNotifier n, Units u) async {
    await showCalmSheet<void>(
      context,
      builder: (_) => _SlotSheet(
        we: we,
        units: u,
        onSave: (x) => n.replaceAt(i, x),
        onRemove: () => n.removeAt(i),
        onExerciseEdited: n.updateExercise,
      ),
    );
  }
}

/// One exercise of the workout: targets with steppers, swap it, edit it in the library, or remove it.
class _SlotSheet extends StatefulWidget {
  const _SlotSheet({
    required this.we,
    required this.units,
    required this.onSave,
    required this.onRemove,
    required this.onExerciseEdited,
  });
  final WorkoutExercise we;
  final Units units;
  final ValueChanged<WorkoutExercise> onSave;
  final VoidCallback onRemove;
  final ValueChanged<Exercise> onExerciseEdited;

  @override
  State<_SlotSheet> createState() => _SlotSheetState();
}

class _SlotSheetState extends State<_SlotSheet> {
  late WorkoutExercise _x = widget.we;

  Units get _u => widget.units;
  TrackingType get _t => _x.exercise.trackingType;

  /// Weight step in the display unit.
  double get _wStep => _u.w == 'kg' ? 2.5 : 5;

  void _set(WorkoutExercise x) => setState(() => _x = x);

  void _sets(int d) => _set(_x.copyWith(targetSets: (_x.targetSets + d).clamp(1, 20)));

  void _value(int d) => _set(switch (_t) {
    TrackingType.repsWeight || TrackingType.reps => _x.copyWith(targetReps: ((_x.targetReps ?? 10) + d).clamp(1, 100)),
    TrackingType.time => _x.copyWith(targetDurationSec: ((_x.targetDurationSec ?? 60) + d * 15).clamp(5, 3600)),
    TrackingType.distance => _x.copyWith(
      targetDistance: ((_x.targetDistance ?? 1) + d * 0.5).roundTo(0.5).clamp(0.5, 500).toDouble(),
    ),
  });

  void _weight(int d) {
    final out = _x.targetWeight == null ? 0.0 : _u.weightOut(_x.targetWeight!);
    final next = (out + d * _wStep).roundTo(_wStep);
    _set(next <= 0 ? _x.copyWith(clearWeight: true) : _x.copyWith(targetWeight: _u.weightIn(next)));
  }

  String get _valueText => switch (_t) {
    TrackingType.repsWeight || TrackingType.reps => '${_x.targetReps ?? '–'}',
    TrackingType.time => _x.targetDurationSec == null ? '–' : formatDuration(_x.targetDurationSec!),
    TrackingType.distance => _x.targetDistance?.trim ?? '–',
  };

  String get _valueUnit => switch (_t) {
    TrackingType.repsWeight || TrackingType.reps => 'reps',
    TrackingType.time => 'min:sec',
    TrackingType.distance => _x.exercise.unit,
  };

  Future<void> _typeValue() async {
    final v = await promptNumber(
      context,
      title: switch (_t) {
        TrackingType.time => 'Duration in seconds',
        TrackingType.distance => 'Distance',
        _ => 'Reps',
      },
      initial: switch (_t) {
        TrackingType.time => _x.targetDurationSec?.toDouble(),
        TrackingType.distance => _x.targetDistance,
        _ => _x.targetReps?.toDouble(),
      },
      unit: switch (_t) {
        TrackingType.time => 'sec',
        TrackingType.distance => _x.exercise.unit,
        _ => null,
      },
      decimal: _t == TrackingType.distance,
    );
    if (v == null || v <= 0) return;
    _set(switch (_t) {
      TrackingType.time => _x.copyWith(targetDurationSec: v.round()),
      TrackingType.distance => _x.copyWith(targetDistance: v),
      _ => _x.copyWith(targetReps: v.round()),
    });
  }

  Future<void> _typeWeight() async {
    final v = await promptNumber(
      context,
      title: 'Weight',
      initial: _x.targetWeight == null ? null : _u.weightOut(_x.targetWeight!).roundTo(0.1),
      unit: _u.w,
    );
    if (v == null) return;
    _set(v <= 0 ? _x.copyWith(clearWeight: true) : _x.copyWith(targetWeight: _u.weightIn(v)));
  }

  Future<void> _swap() async {
    final e = await Routes.push<Exercise>(context, const ExercisePickerScreen(title: 'Swap exercise'));
    if (e != null && mounted) _set(_x.withExercise(e));
  }

  Future<void> _editExercise() async {
    final e = await Routes.push<Exercise>(context, ExerciseEditorScreen(exercise: _x.exercise, canDelete: false));
    if (e == null || !mounted) return;
    widget.onExerciseEdited(e);
    _set(_x.withExercise(e));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(_x.exercise.name, style: AppText.heading(c)),
          SubText(_x.exercise.subtitle),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                TextLink('Swap', size: 13, onTap: _swap),
                const SizedBox(width: 20),
                TextLink('Edit exercise →', size: 13, onTap: _editExercise),
              ],
            ),
          ),
          StepperValue(
            top: 18,
            value: '${_x.targetSets}',
            unit: 'sets',
            onMinus: () => _sets(-1),
            onPlus: () => _sets(1),
          ),
          StepperValue(
            top: 18,
            value: _valueText,
            unit: _valueUnit,
            onMinus: () => _value(-1),
            onPlus: () => _value(1),
            onTapValue: _typeValue,
          ),
          if (_t == TrackingType.repsWeight)
            StepperValue(
              top: 18,
              value: _x.targetWeight == null ? '–' : _u.fmtWeight(_x.targetWeight!),
              unit: _x.targetWeight == null ? '${_u.w} · optional' : _u.w,
              onMinus: _x.targetWeight == null ? null : () => _weight(-1),
              onPlus: () => _weight(1),
              onTapValue: _typeWeight,
            ),
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text('Tap a number to type it.', style: AppText.tiny(c), textAlign: TextAlign.center),
          ),
          const SizedBox(height: 22),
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
                    widget.onSave(_x);
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
