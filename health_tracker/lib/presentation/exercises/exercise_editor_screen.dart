import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/theme.dart';
import '../../core/exercises/domain/exercise_entity.dart';
import '../../core/exercises/state/exercise_provider.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../common/widgets/widgets.dart';

/// Create or edit an exercise (F-WO-01). Pops the saved exercise.
class ExerciseEditorScreen extends ConsumerStatefulWidget {
  const ExerciseEditorScreen({super.key, this.exercise, this.initialName = ''});
  final Exercise? exercise;
  final String initialName;

  @override
  ConsumerState<ExerciseEditorScreen> createState() => _ExerciseEditorScreenState();
}

class _ExerciseEditorScreenState extends ConsumerState<ExerciseEditorScreen> {
  late final _name = TextEditingController(text: widget.exercise?.name ?? widget.initialName);
  late final _muscles = TextEditingController(text: widget.exercise?.muscleGroups.join(', ') ?? '');
  late final _equipment = TextEditingController(text: widget.exercise?.equipment ?? '');
  late final _notes = TextEditingController(text: widget.exercise?.notes ?? '');
  late ExerciseCategory _cat = widget.exercise?.category ?? ExerciseCategory.other;
  late TrackingType _type = widget.exercise?.trackingType ?? TrackingType.repsWeight;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _muscles, _equipment, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final base = widget.exercise ?? const Exercise(name: '');
      final e = base.copyWith(
        name: _name.text.trim(),
        muscleGroups: _muscles.text.split(',').map((s) => s.trim().toLowerCase()).where((s) => s.isNotEmpty).toList(),
        equipment: _equipment.text.trim(),
        category: _cat,
        trackingType: _type,
        unit: _type == TrackingType.distance ? 'km' : 'kg',
        notes: _notes.text.trim(),
      );
      final id = await ref.read(saveExerciseProvider)(e);
      if (mounted) Navigator.pop(context, e.copyWith(id: id));
    } catch (e) {
      if (mounted) context.toast(ExceptionMapper.message(e));
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final editing = widget.exercise?.id != null;
    return CalmScaffold(
      scroll: true,
      top: TopRow(
        left: const CloseLink(),
        center: Text(editing ? 'Edit exercise' : 'New exercise'),
        right: editing
            ? TextLink(
                'Delete',
                size: 13,
                onTap: () async {
                  if (await confirm(
                    context,
                    title: 'Delete ${widget.exercise!.name}?',
                    message: 'Logged sets stay in your history.',
                    confirmLabel: 'Delete',
                    destructive: true,
                  )) {
                    await ref.read(deleteExerciseProvider)(widget.exercise!.id!);
                    if (context.mounted) Navigator.pop(context);
                  }
                },
              )
            : const SizedBox(width: 12),
      ),
      bottom: PillButton('Save', onPressed: _save, busy: _busy),
      children: [
        const SizedBox(height: 22),
        FieldInput(label: 'Name', controller: _name, autofocus: widget.exercise == null && widget.initialName.isEmpty),
        FieldInput(label: 'Muscle groups', controller: _muscles, hint: 'quads, glutes'),
        FieldInput(label: 'Equipment', controller: _equipment, hint: 'barbell'),
        const SectionLabel('Tracked as'),
        RadioList<TrackingType>(
          values: TrackingType.values,
          selected: _type,
          label: (t) => t.label,
          onChanged: (t) => setState(() => _type = t),
        ),
        const SectionLabel('Category'),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Wrap(
            spacing: 16,
            runSpacing: 10,
            children: [
              for (final k in ExerciseCategory.values)
                GestureDetector(
                  onTap: () => setState(() => _cat = k),
                  child: Text(
                    k.label,
                    style: TextStyle(
                      fontSize: 14,
                      color: k == _cat ? c.text : c.mute,
                      fontWeight: k == _cat ? FontWeight.w500 : FontWeight.w400,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        FieldInput(label: 'Notes · optional', controller: _notes, maxLines: 3),
      ],
    );
  }
}
