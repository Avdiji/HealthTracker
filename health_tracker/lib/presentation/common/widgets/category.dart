import 'package:flutter/material.dart';

import '../../../config/theme.dart';
import '../../../core/exercises/domain/exercise_entity.dart';
import '../../../l10n/labels.dart';
import 'charts/charts.dart';
import 'charts/mini_charts.dart';

/// How an exercise category looks everywhere: one icon and one colour.
extension ExerciseCategoryStyle on ExerciseCategory {
  IconData get icon => switch (this) {
    ExerciseCategory.legs => Icons.directions_walk,
    ExerciseCategory.push => Icons.fitness_center,
    ExerciseCategory.pull => Icons.rowing,
    ExerciseCategory.core => Icons.self_improvement,
    ExerciseCategory.cardio => Icons.directions_run,
    ExerciseCategory.other => Icons.sports_gymnastics,
  };

  Color tint(AppColors c) => switch (this) {
    ExerciseCategory.legs => c.legs,
    ExerciseCategory.push => c.push,
    ExerciseCategory.pull => c.pull,
    ExerciseCategory.core => c.core,
    ExerciseCategory.cardio => c.cardio,
    ExerciseCategory.other => c.mute,
  };
}

/// Round marker of an exercise category.
class CategoryMark extends StatelessWidget {
  const CategoryMark(this.category, {super.key, this.size = 34});
  final ExerciseCategory category;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: category.tint(context.c).withValues(alpha: 0.14), shape: BoxShape.circle),
    child: Icon(category.icon, size: size * 0.5, color: category.tint(context.c), semanticLabel: category.label),
  );
}

/// Sets per category of a workout: a [SplitBar] with a caption ("Push 9 · Core 3").
class CategorySplit extends StatelessWidget {
  const CategorySplit(this.split, {super.key, this.note, this.top = 10});
  final List<(ExerciseCategory, int)> split;

  /// Muted text on the right of the caption ("3 days ago").
  final String? note;
  final double top;

  @override
  Widget build(BuildContext context) {
    final c = context.c;

    if (split.isEmpty && note == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SplitBar([for (final (k, n) in split) (n, k.tint(c))], top: top),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(
              child: ChartLegend([
                for (final (k, n) in split) (ChartLegend.square(k.tint(c), round: true), '${k.label} $n'),
              ], top: 0),
            ),
            if (note != null) Text(note!, style: AppText.caption(c)),
          ],
        ),
      ],
    );
  }
}
