import 'package:flutter/material.dart';

import '../../../config/theme.dart';
import '../../../core/schedule/domain/schedule_entity.dart';
import '../../../core/workouts/domain/workout_entity.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../common/widgets/widgets.dart';

/// "Bench press, Overhead press, Dips +2"
String exerciseNames(Workout w, {int max = 3}) {
  final names = w.exercises.map((e) => e.exercise.name);
  return '${names.take(max).join(', ')}${names.length > max ? ' +${names.length - max}' : ''}';
}

/// Top of Train → Workouts: the running workout, the planned one, or without plans the one done last, with the one big button of the tab.
class WorkoutHero extends StatelessWidget {
  const WorkoutHero({
    super.key,
    required this.caption,
    required this.title,
    required this.subtitle,
    this.workout,
    required this.action,
    required this.onAction,
    this.onTap,
  });

  final String caption;
  final String title;
  final String subtitle;

  /// Shows its split when set.
  final Workout? workout;
  final String action;
  final VoidCallback onAction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionLabel(caption, top: 34),
            Text(title, style: AppText.title(context.c)),
            SubText(subtitle),
            if (workout != null) CategorySplit(workout!.setsByCategory, top: 16),
          ],
        ),
      ),
      const SizedBox(height: 20),
      PillButton(action, onPressed: onAction),
    ],
  );
}

/// A name with "Today" or "Missed" behind it.
class _DueTitle extends StatelessWidget {
  const _DueTitle(this.name, this.plan, {required this.style});
  final String name;
  final PlannedWorkout plan;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final missed = plan.isMissed(Days.today);
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(name, style: style),
        Tag(missed ? l10n.missed : l10n.today, tone: missed ? TagTone.warn : TagTone.accent),
      ],
    );
  }
}

/// One saved workout: its exercises, split and when it was last done.
class WorkoutRow extends StatelessWidget {
  const WorkoutRow({super.key, required this.workout, this.lastDone, this.plan, required this.onTap, this.onStart});
  final Workout workout;
  final DateTime? lastDone;

  /// Set when it is due today or was missed.
  final PlannedWorkout? plan;
  final VoidCallback onTap;

  /// Null while another workout is running.
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) => ListRow(
    title: workout.name,
    titleWidget: plan == null ? null : _DueTitle(workout.name, plan!, style: AppText.body(context.c)),
    subtitle: workout.exercises.isEmpty ? l10n.noExercisesYet : exerciseNames(workout),
    below: CategorySplit(workout.setsByCategory, note: lastDone == null ? null : DateFmt.relativeDays(lastDone!)),
    padding: const EdgeInsets.symmetric(vertical: 14),
    trailing: onStart == null ? null : RowAction(l10n.start, onTap: onStart!),
    onTap: onTap,
  );
}
