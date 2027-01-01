import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../core/schedule/domain/schedule_entity.dart';
import '../../core/schedule/state/schedule_provider.dart';
import '../../core/sessions/state/active_session_provider.dart';
import '../../core/workouts/data/workout_repo_impl.dart';
import '../../services/android/notification_service.dart';
import '../../utils/extensions/date_ext.dart';
import '../common/widgets/widgets.dart';
import '../session/active_session_screen.dart';

/// Asks for notifications once something is planned; Android shows the question only when it is still open.
Future<void> allowReminders(WidgetRef ref) async {
  try {
    await ref.read(notificationServiceProvider).requestPermission();
  } catch (_) {
    // Without them, Today still shows what was missed.
  }
}

/// Asks for the new day of a planned workout.
Future<void> movePlanned(BuildContext context, WidgetRef ref, PlannedWorkout planned) async {
  final today = Days.today;
  final d = await showDatePicker(
    context: context,
    helpText: l10n.moveNamedTo(planned.name),
    initialDate: planned.isMissed(today) ? today : today.addDays(1),
    firstDate: today,
    lastDate: today.addDays(365),
  );
  if (d == null || !context.mounted) return;
  await ref.read(movePlannedProvider)(planned, d);
  if (context.mounted) context.toast(l10n.movedNamed(planned.name, DateFmt.dayLong(d)));
}

/// A planned workout in the overview: due, or missed and waiting for a decision (F-WO-12).
class PlannedEvent extends ConsumerWidget {
  const PlannedEvent(this.planned, {super.key, required this.canStart});
  final PlannedWorkout planned;

  /// False while another workout is running.
  final bool canStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final missed = planned.isMissed(Days.today);
    return TimelineEvent(
      kind: missed ? EventKind.pending : EventKind.now,
      time: missed ? l10n.missedOn(DateFmt.dayLong(planned.day)) : l10n.plannedToday,
      title: planned.name,
      trailingWidget: canStart ? RowAction(l10n.start, onTap: () => _start(context, ref)) : null,
      child: Row(
        children: [
          TextLink(l10n.move, size: 13, onTap: () => movePlanned(context, ref, planned)),
          const SizedBox(width: 20),
          TextLink(l10n.skip, size: 13, onTap: () => _skip(context, ref)),
        ],
      ),
    );
  }

  Future<void> _start(BuildContext context, WidgetRef ref) async {
    final w = await ref.read(workoutRepoProvider).byId(planned.workoutId);
    if (w == null) return;
    await ref.read(activeSessionProvider.notifier).start(workout: w);
    if (context.mounted) await Routes.push(context, const ActiveSessionScreen());
  }

  Future<void> _skip(BuildContext context, WidgetRef ref) async {
    await ref.read(skipPlannedProvider)(planned);
    if (context.mounted) context.toast(l10n.skippedNamed(planned.name));
  }
}
