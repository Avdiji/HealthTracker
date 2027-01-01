import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/exercises/data/exercise_repo_impl.dart';
import '../../core/exercises/domain/exercise_entity.dart';
import '../../core/sessions/domain/session_entity.dart';
import '../../core/sessions/domain/session_usecases.dart';
import '../../core/sessions/domain/set_log_entity.dart';
import '../../core/sessions/state/session_history_provider.dart';
import '../../core/settings/state/profile_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../core/workouts/data/workout_repo_impl.dart';
import '../../core/workouts/domain/workout_entity.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../../utils/extensions/date_ext.dart';
import '../common/widgets/widgets.dart';
import '../exercises/exercise_picker_screen.dart';
import 'widgets/set_inputs.dart';

/// Logs a workout that is already over, by default on [day]: asks for a saved workout or an empty one, then opens the
/// editor (F-WO-15).
Future<void> logWorkout(BuildContext context, WidgetRef ref, {required DateTime day}) async {
  try {
    // Not through workoutsProvider: it is paused while no visible screen shows it.
    final workouts = await ref.read(workoutRepoProvider).getAll();
    if (!context.mounted) return;
    Workout? workout;
    if (workouts.isNotEmpty) {
      final i = await pickOne<int>(
        context,
        title: l10n.logWorkout,
        values: [for (var i = 0; i <= workouts.length; i++) i],
        label: (i) => i < workouts.length ? workouts[i].name : l10n.blankWorkout,
      );
      if (i == null) return;
      if (i < workouts.length) workout = workouts[i];
    }
    final draft = workout == null ? const <LoggedExercise>[] : await ref.read(draftLogProvider)(workout);
    if (!context.mounted) return;
    await Routes.push<void>(
      context,
      LogEditorScreen(
        session: Session(name: workout?.name ?? Session.defaultName, workoutId: workout?.id, startedAt: day),
        exercises: draft,
      ),
    );
  } catch (e) {
    if (context.mounted) context.toast(ExceptionMapper.message(e));
  }
}

/// A finished workout on one page: name, day and every set. For new ones on any past day and to correct logged ones.
/// Nothing is stored before "Save", and a running workout isn't touched.
class LogEditorScreen extends ConsumerStatefulWidget {
  const LogEditorScreen({super.key, required this.session, this.exercises = const []});

  LogEditorScreen.edit(this.session, {super.key})
    : exercises = [
        for (final g in session.byExercise)
          (
            exercise: Exercise(id: g.first.exerciseId, name: g.first.exerciseName, trackingType: g.first.trackingType),
            sets: g,
          ),
      ];

  /// Without an id it is a new one.
  final Session session;
  final List<LoggedExercise> exercises;

  @override
  ConsumerState<LogEditorScreen> createState() => _LogEditorScreenState();
}

class _LogEditorScreenState extends ConsumerState<LogEditorScreen> {
  late final _name = TextEditingController(
    // The default name stays language-independent.
    text: widget.session.name == Session.defaultName ? '' : widget.session.name,
  );
  late final List<LoggedExercise> _items = [
    for (final e in widget.exercises) (exercise: e.exercise, sets: [...e.sets]),
  ];
  late DateTime _day = widget.session.startedAt.dateOnly;
  bool _dirty = false;
  bool _busy = false;

  bool get _isNew => widget.session.id == null;

  @override
  void initState() {
    super.initState();
    if (!_isNew) _loadExercises();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// Logged sets only know the name and type of their exercise, not its unit.
  Future<void> _loadExercises() async {
    final all = {for (final e in await ref.read(exerciseRepoProvider).getAll()) e.id: e};
    if (!mounted) return;
    setState(() {
      for (final (i, x) in _items.indexed) {
        _items[i] = (exercise: all[x.exercise.id] ?? x.exercise, sets: x.sets);
      }
    });
  }

  void _change(VoidCallback f) => setState(() {
    f();
    _dirty = true;
  });

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final name = _name.text.trim();
      await ref.read(saveLogProvider)(
        widget.session.copyWith(name: name.isEmpty ? Session.defaultName : name),
        _items,
        day: _day,
        bmr: ref.read(currentBmrProvider),
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) context.toast(ExceptionMapper.message(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmDiscard() async {
    if (await confirm(
          context,
          title: l10n.discardChangesQ,
          message: l10n.editsNotSaved,
          confirmLabel: l10n.discard,
          cancelLabel: l10n.keepEditing,
          destructive: true,
        ) &&
        mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _pickDay() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(2020),
      lastDate: Days.today,
    );
    if (d != null && mounted) _change(() => _day = d.dateOnly);
  }

  Future<void> _addExercise() async {
    final e = await Routes.push<Exercise>(context, const ExercisePickerScreen());
    if (e == null || !mounted) return;
    final added = await ref.read(draftLogProvider).added(e);
    if (mounted) _change(() => _items.add(added));
  }

  Future<void> _editSet(LoggedExercise x, int i) => showCalmSheet<void>(
    context,
    builder: (_) =>
        _SetSheet(exercise: x.exercise, number: i + 1, set: x.sets[i], onSave: (s) => _change(() => x.sets[i] = s)),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final u = ref.watch(unitsProvider);
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: CalmScaffold(
        top: TopRow(
          left: const CloseLink(),
          center: Text(_isNew ? l10n.logWorkout : l10n.editWorkout, style: AppText.small(c)),
          right: const SizedBox(width: 12),
        ),
        bottom: PillButton(l10n.save, busy: _busy, onPressed: _items.any((x) => x.sets.isNotEmpty) ? _save : null),
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 30),
            child: TextField(
              controller: _name,
              onChanged: (_) => _change(() {}),
              minLines: 1,
              maxLines: 3,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.done,
              textCapitalization: TextCapitalization.sentences,
              style: AppText.title(c),
              decoration: InputDecoration.collapsed(
                hintText: l10n.nameWorkout,
                hintStyle: AppText.title(c).copyWith(color: c.mute),
              ),
            ),
          ),
          FieldRow(top: 12, label: l10n.day, value: _day.isToday ? l10n.today : DateFmt.dayLong(_day), onTap: _pickDay),
          for (final x in _items) ...[
            SectionLabel(
              x.exercise.name,
              trailing: DeleteButton(l10n.removeFromWorkout, onTap: () => _change(() => _items.remove(x))),
            ),
            for (final (i, s) in x.sets.indexed)
              ListRow(
                topBorder: i == 0,
                title: l10n.setNumber('${i + 1}'),
                trailing: Text(
                  s.label(w: u.fmtWeight, unit: u.w, distanceUnit: x.exercise.unitLabel),
                  style: AppText.body(c),
                ),
                onTap: () => _editSet(x, i),
                onDelete: () => _change(() => x.sets.removeAt(i)),
              ),
            AddRow(
              l10n.addSet,
              topBorder: x.sets.isEmpty,
              onTap: () => _change(
                () => x.sets.add(x.sets.isEmpty ? DraftLogUseCase.newSet(x.exercise) : x.sets.last.copyAsNew()),
              ),
            ),
          ],
          const SizedBox(height: 26),
          AddRow(l10n.addExercise, topBorder: true, onTap: _addExercise),
        ],
      ),
    );
  }
}

/// One set with steppers.
class _SetSheet extends StatefulWidget {
  const _SetSheet({required this.exercise, required this.number, required this.set, required this.onSave});
  final Exercise exercise;
  final int number;
  final SetLog set;
  final ValueChanged<SetLog> onSave;

  @override
  State<_SetSheet> createState() => _SetSheetState();
}

class _SetSheetState extends State<_SetSheet> {
  late SetLog _s = widget.set;

  void _set(SetLog s) => setState(() => _s = s);

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.exercise.name, style: AppText.heading(context.c)),
        SubText(l10n.setNumber('${widget.number}')),
        SetInputs(
          exercise: widget.exercise,
          weight: _s.weight ?? 0,
          reps: _s.reps ?? 0,
          durationSec: _s.durationSec ?? 0,
          distance: _s.distance ?? 0,
          onWeight: (v) => _set(_s.copyWith(weight: v < 0 ? 0 : v)),
          onReps: (v) => _set(_s.copyWith(reps: v < 0 ? 0 : v)),
          onDuration: (v) => _set(_s.copyWith(durationSec: v < 0 ? 0 : v)),
          onDistance: (v) => _set(_s.copyWith(distance: v < 0 ? 0 : v)),
        ),
        const SizedBox(height: 24),
        PillButton(
          l10n.done,
          height: 46,
          onPressed: () {
            widget.onSave(_s);
            Navigator.pop(context);
          },
        ),
      ],
    ),
  );
}
