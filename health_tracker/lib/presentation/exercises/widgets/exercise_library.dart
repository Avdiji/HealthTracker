import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/theme.dart';
import '../../../core/assistant/state/assistant_provider.dart';
import '../../../core/exercises/domain/exercise_entity.dart';
import '../../../core/exercises/state/exercise_provider.dart';
import '../../../core/progress/state/progress_provider.dart';
import '../../../core/settings/state/settings_provider.dart';
import '../../common/widgets/widgets.dart';

/// Search, category filter and the exercises grouped by category. The Train tab and the exercise picker share it,
/// so the library looks the same wherever it opens.
class ExerciseLibrary extends ConsumerStatefulWidget {
  const ExerciseLibrary({super.key, required this.search, required this.onTap});

  /// Owned by the screen, which may use the text as the name of a new exercise.
  final TextEditingController search;
  final ValueChanged<Exercise> onTap;

  @override
  ConsumerState<ExerciseLibrary> createState() => _ExerciseLibraryState();
}

class _ExerciseLibraryState extends ConsumerState<ExerciseLibrary> {
  ExerciseCategory? _category;

  @override
  Widget build(BuildContext context) => AsyncView(
    ref.watch(exercisesProvider),
    builder: (all) {
      if (all.isEmpty) {
        return EmptyState(ref.watch(assistantAvailableProvider) ? l10n.noExercisesYetLong : l10n.noExercisesYetNoAi);
      }
      final used = ExerciseCategory.values.where((k) => all.any((e) => e.category == k)).toList();
      final category = used.contains(_category) ? _category : null;
      final q = widget.search.text.trim().toLowerCase();
      final hits = all
          .where(
            (e) =>
                (category == null || e.category == category) &&
                (q.isEmpty || e.name.toLowerCase().contains(q) || e.muscleGroups.any((m) => m.contains(q))),
          )
          .toList();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SearchInput(
            controller: widget.search,
            hint: l10n.searchExercises,
            onChanged: (_) => setState(() {}),
            top: 18,
          ),
          if (used.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Seg<ExerciseCategory?>(
                values: [null, ...used],
                selected: category,
                label: (k) => k?.label ?? l10n.all,
                onChanged: (k) => setState(() => _category = k),
              ),
            ),
          if (hits.isEmpty) EmptyState(l10n.noMatch),
          for (final k in used)
            if (hits.any((e) => e.category == k)) ...[
              SectionLabel('${k.label} · ${hits.where((e) => e.category == k).length}', top: 24),
              Hairlines(top: 6, children: [for (final e in hits.where((e) => e.category == k)) _row(e)]),
            ],
        ],
      );
    },
  );

  Widget _row(Exercise e) {
    final u = ref.watch(unitsProvider);
    final series = ref.watch(exerciseSeriesProvider)[e.id] ?? const <double>[];
    return ListRow(
      leading: CategoryMark(e.category),
      title: e.name,
      subtitle: e.shortSubtitle,
      trailing: series.length < 3
          ? null
          : Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Sparkline(series, color: e.category.tint(context.c)),
            ),
      trailingText: ref
          .watch(bestSetsProvider)
          .value?[e.id]
          ?.label(w: u.fmtWeight, unit: u.w, distanceUnit: e.unitLabel),
      onTap: () => widget.onTap(e),
    );
  }
}
