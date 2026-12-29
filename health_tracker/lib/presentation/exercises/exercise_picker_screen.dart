import 'package:flutter/material.dart';

import '../../config/routes.dart';
import '../../core/exercises/domain/exercise_entity.dart';
import '../common/widgets/widgets.dart';
import 'exercise_editor_screen.dart';
import 'widgets/exercise_library.dart';

/// Picks an exercise from the library; pops it.
class ExercisePickerScreen extends StatefulWidget {
  const ExercisePickerScreen({super.key, this.title});

  /// "Add exercise" by default.
  final String? title;

  @override
  State<ExercisePickerScreen> createState() => _ExercisePickerScreenState();
}

class _ExercisePickerScreenState extends State<ExercisePickerScreen> {
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CalmScaffold(
      top: TopRow(
        left: const CloseLink(),
        center: Text(widget.title ?? l10n.addExercise),
        right: TextLink(
          '＋ ${l10n.newItem}',
          size: 13,
          onTap: () async {
            final e = await Routes.push<Exercise>(context, ExerciseEditorScreen(initialName: _q.text.trim()));
            if (e != null && context.mounted) Navigator.pop(context, e);
          },
        ),
      ),
      children: [ExerciseLibrary(search: _q, onTap: (e) => Navigator.pop(context, e))],
    );
  }
}
