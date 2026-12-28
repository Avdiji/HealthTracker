import 'package:flutter/material.dart';

import '../../../config/theme.dart';
import '../../../core/workouts/domain/workout_entity.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../common/widgets/widgets.dart';

/// "Bench press, Overhead press, Dips +2"
String exerciseNames(Workout w, {int max = 3}) {
  final names = w.exercises.map((e) => e.exercise.name);
  return '${names.take(max).join(', ')}${names.length > max ? ' +${names.length - max}' : ''}';
}

/// Top of Train → Workouts: the running workout, or the one done last, with the one big button of the tab.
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

/// One saved workout: its exercises, split and when it was last done.
class WorkoutRow extends StatelessWidget {
  const WorkoutRow({super.key, required this.workout, this.lastDone, required this.onTap, this.onStart});
  final Workout workout;
  final DateTime? lastDone;
  final VoidCallback onTap;

  /// Null while another workout is running.
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) => ListRow(
    title: workout.name,
    subtitle: workout.exercises.isEmpty ? 'No exercises yet' : exerciseNames(workout),
    below: CategorySplit(workout.setsByCategory, note: lastDone == null ? null : DateFmt.relativeDays(lastDone!)),
    padding: const EdgeInsets.symmetric(vertical: 14),
    trailing: onStart == null ? null : RowAction('Start', onTap: onStart!),
    onTap: onTap,
  );
}
