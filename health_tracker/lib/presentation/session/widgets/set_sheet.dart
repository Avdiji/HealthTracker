import 'package:flutter/material.dart';

import '../../../config/theme.dart';
import '../../../core/exercises/domain/exercise_entity.dart';
import '../../../core/sessions/domain/set_log_entity.dart';
import '../../common/widgets/widgets.dart';
import 'set_inputs.dart';

/// One set with steppers.
class SetSheet extends StatefulWidget {
  const SetSheet({super.key, required this.exercise, required this.number, required this.set, required this.onSave});
  final Exercise exercise;
  final int number;
  final SetLog set;
  final ValueChanged<SetLog> onSave;

  @override
  State<SetSheet> createState() => _SetSheetState();
}

class _SetSheetState extends State<SetSheet> {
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
