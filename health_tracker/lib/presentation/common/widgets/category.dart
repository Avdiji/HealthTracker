import 'package:flutter/material.dart';

import '../../../config/theme.dart';
import '../../../core/exercises/domain/exercise_entity.dart';
import '../../../core/workouts/domain/workout_entity.dart';
import 'charts/mini_charts.dart';

/// How an exercise category looks everywhere: one icon and one tint of the accent colour.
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
    ExerciseCategory.legs => c.accent,
    ExerciseCategory.push => c.accent.withValues(alpha: 0.7),
    ExerciseCategory.pull => c.accent.withValues(alpha: 0.45),
    ExerciseCategory.core => c.accent.withValues(alpha: 0.25),
    ExerciseCategory.cardio => c.mute.withValues(alpha: 0.7),
    ExerciseCategory.other => c.mute.withValues(alpha: 0.35),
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
    decoration: BoxDecoration(color: context.c.soft, shape: BoxShape.circle),
    child: Icon(category.icon, size: size * 0.5, color: context.c.accent, semanticLabel: category.label),
  );
}

/// Sets per category of a workout: a [SplitBar] with a caption ("Push 9 · Core 3").
class WorkoutSplit extends StatelessWidget {
  const WorkoutSplit(this.workout, {super.key, this.note, this.top = 10});
  final Workout workout;

  /// Muted text on the right of the caption ("3 days ago").
  final String? note;
  final double top;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final split = workout.setsByCategory;
    if (split.isEmpty && note == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SplitBar([for (final (k, n) in split) (n, k.tint(c))], top: top),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(child: Text(split.map((s) => '${s.$1.label} ${s.$2}').join(' · '), style: AppText.caption(c))),
            if (note != null) Text(note!, style: AppText.caption(c)),
          ],
        ),
      ],
    );
  }
}
