import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../core/exercises/domain/exercise_entity.dart';
import '../../core/exercises/state/exercise_provider.dart';
import '../common/widgets/widgets.dart';
import 'exercise_editor_screen.dart';

/// Picks an exercise from the library; pops it.
class ExercisePickerScreen extends ConsumerStatefulWidget {
  const ExercisePickerScreen({super.key, this.title = 'Add exercise'});
  final String title;

  @override
  ConsumerState<ExercisePickerScreen> createState() => _ExercisePickerScreenState();
}

class _ExercisePickerScreenState extends ConsumerState<ExercisePickerScreen> {
  final _q = TextEditingController();
  ExerciseCategory? _cat;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _q.text.trim().toLowerCase();
    return CalmScaffold(
      top: TopRow(
        left: const CloseLink(),
        center: Text(widget.title),
        right: TextLink(
          '＋ New',
          size: 13,
          onTap: () async {
            final e = await Routes.push<Exercise>(context, ExerciseEditorScreen(initialName: _q.text.trim()));
            if (e != null && context.mounted) Navigator.pop(context, e);
          },
        ),
      ),
      children: [
        SearchInput(controller: _q, hint: 'Search exercises', onChanged: (_) => setState(() {})),
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Seg<ExerciseCategory?>(
              values: [null, ...ExerciseCategory.values],
              selected: _cat,
              label: (c) => c?.label ?? 'All',
              onChanged: (c) => setState(() => _cat = c),
            ),
          ),
        ),
        AsyncView(
          ref.watch(exercisesProvider),
          builder: (all) => Hairlines(
            top: 10,
            children: [
              for (final e in all.where(
                (e) =>
                    (_cat == null || e.category == _cat) &&
                    (q.isEmpty || e.name.toLowerCase().contains(q) || e.muscleGroups.any((m) => m.contains(q))),
              ))
                ListRow(title: e.name, subtitle: e.subtitle, onTap: () => Navigator.pop(context, e)),
            ],
          ),
        ),
      ],
    );
  }
}
