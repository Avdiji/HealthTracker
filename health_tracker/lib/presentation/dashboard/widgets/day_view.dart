import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/routes.dart';
import '../../../config/theme.dart';
import '../../../core/approvals/domain/proposal_entity.dart';
import '../../../core/approvals/state/pending_proposals_provider.dart';
import '../../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../../core/nutrition/state/daily_log_provider.dart';
import '../../../core/plans/state/active_plan_provider.dart';
import '../../../core/sessions/state/active_session_provider.dart';
import '../../../core/sessions/state/session_history_provider.dart';
import '../../../core/settings/state/settings_provider.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../../utils/extensions/num_ext.dart';
import '../../approvals/approvals_inbox_screen.dart';
import '../../approvals/proposal_review_screen.dart';
import '../../common/widgets/widgets.dart';
import '../../nutrition/add_food_screen.dart';
import '../../nutrition/widgets/meal_sheet.dart';
import '../../session/active_session_screen.dart';
import '../../session/session_summary_screen.dart';

/// Day: "kcal left" as the main number, a protein line, then the day as a timeline.
class DayView extends ConsumerWidget {
  const DayView({super.key, required this.day});
  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final u = ref.watch(unitsProvider);
    final s = ref.watch(daySummaryProvider(day));
    final eaten = s.eaten;
    final goal = s.goal;
    final pending = ref.watch(pendingProposalsProvider).value ?? const <Proposal>[];
    final sessions = ref.watch(sessionsInRangeProvider((day.dateOnly, day.dateOnly.addDays(1)))).value ?? const [];
    final plan = ref.watch(activePlanProvider).value;
    final running = ref.watch(runningSessionProvider).value;
    final isToday = day.isToday;
    final isPast = day.isBefore(Days.today);

    final events = <(int, Widget)>[];

    // Meals: one event per meal that has entries.
    for (final meal in Meal.values) {
      final entries = s.entries.where((e) => e.meal == meal).toList();
      final mealProposals = pending.where(
        (p) => p.kind == ProposalKind.mealLog && p.payload['meal'] == meal.name && p.payload['day'] == day.dayKey,
      );
      for (final p in mealProposals) {
        final t = p.payload['time'] as String?;
        final minutes = t == null ? meal.defaultMinutes : int.parse(t.substring(0, 2)) * 60 + int.parse(t.substring(3));
        events.add((
          minutes,
          TimelineEvent(
            kind: EventKind.pending,
            time: '${t ?? DateFmt.time(p.createdAt)} · ${meal.label} · from Claude',
            title: p.payload['title'] as String? ?? p.title,
            trailing: 'Review',
            trailingLink: true,
            onTap: () => Routes.push(context, ProposalReviewScreen(id: p.id!)),
          ),
        ));
      }
      if (entries.isNotEmpty) {
        final first = entries.first;
        final names = {for (final e in entries) e.groupTitle ?? e.name}.toList();
        final title = names.length == 1 ? names.first : '${names.first} +${names.length - 1}';
        events.add((
          first.loggedAt.minutesOfDay,
          TimelineEvent(
            kind: EventKind.done,
            time: '${DateFmt.time(first.loggedAt)} · ${meal.label}',
            title: title,
            trailing: u.fmtEnergy(s.mealTotal(meal).kcal),
            onTap: () => showMealSheet(context, day: day, meal: meal),
          ),
        ));
      } else if (mealProposals.isEmpty && !isPast) {
        events.add((
          meal.defaultMinutes,
          TimelineEvent(
            kind: EventKind.future,
            time: meal.label,
            title: 'Add food',
            trailing: '＋',
            onTap: () => Routes.push(context, AddFoodScreen(meal: meal, day: day)),
          ),
        ));
      }
    }

    // Workouts done on this day.
    for (final ses in sessions.where((x) => !x.isRunning)) {
      events.add((
        ses.startedAt.minutesOfDay,
        TimelineEvent(
          kind: EventKind.done,
          time: '${DateFmt.time(ses.startedAt)} · Workout${ses.prCount > 0 ? ' · ${ses.prCount} PR' : ''}',
          title: '${ses.name} · ${ses.durationMin} min',
          trailing: '✓',
          onTap: () => Routes.push(context, SessionSummaryScreen(id: ses.id!)),
        ),
      ));
    }

    // Running session.
    if (running != null && running.startedAt.isSameDay(day)) {
      events.add((
        running.startedAt.minutesOfDay,
        TimelineEvent(
          kind: EventKind.now,
          time: '${DateFmt.time(running.startedAt)} · now',
          title: running.name,
          trailing: 'Resume →',
          trailingLink: true,
          onTap: () => Routes.push(context, const ActiveSessionScreen()),
        ),
      ));
    }

    // Planned workout from the active plan.
    if (plan != null) {
      for (final pd in plan.daysOn(day)) {
        final done = sessions.any((x) => x.workoutId == pd.workout.id || (x.planId == plan.id && !x.isRunning));
        if (done || (running?.workoutId == pd.workout.id && isToday)) continue;
        final minutes = pd.timeOfDay ?? 17 * 60 + 30;
        events.add((
          minutes,
          TimelineEvent(
            kind: isPast ? EventKind.future : EventKind.now,
            time:
                '${pd.timeOfDay == null ? '' : '${DateFmt.minutesOfDay(pd.timeOfDay!)} · '}${isPast ? 'Missed' : 'Planned'}',
            timeColor: isPast ? c.warn : null,
            title: '${pd.workout.name} · ${pd.workout.estimatedMinutes} min',
            trailing: isToday ? 'Start →' : null,
            trailingLink: true,
            onTap: isToday
                ? () async {
                    await ref.read(activeSessionProvider.notifier).start(workout: pd.workout, planId: plan.id);
                    if (context.mounted) await Routes.push(context, const ActiveSessionScreen());
                  }
                : null,
          ),
        ));
      }
    }

    events.sort((a, b) => a.$1.compareTo(b.$1));

    // Other proposals waiting (not meals of this day).
    final others = pending.where((p) => !(p.kind == ProposalKind.mealLog && p.payload['day'] == day.dayKey)).toList();

    final left = goal == null ? null : goal.kcal - eaten.kcal;
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (goal == null) ...[
          HeroNumber(u.fmtEnergy(eaten.kcal)),
          HeroLabel(['${u.e} eaten'], right: ['${eaten.protein.round()} g protein']),
        ] else ...[
          HeroNumber(left! >= 0 ? u.fmtEnergy(left) : '−${u.fmtEnergy(-left)}', color: left < 0 ? c.amber : null),
          HeroLabel(
            [left >= 0 ? '${u.e} left of ${u.fmtEnergy(goal.kcal)}' : '${u.e} over ${u.fmtEnergy(goal.kcal)}'],
            right: [Bold('${eaten.protein.round()}'), ' / ${goal.protein.round()} g protein'],
          ),
          HairlineProgress(eaten.kcal / goal.kcal, color: left < 0 ? c.amber : null),
        ],
        if (s.out != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'burned ≈ ${u.fmtEnergy(s.out!.total)} · balance ${s.balance!.signedGrouped}',
              style: AppText.tiny(c),
            ),
          ),
        if (others.isNotEmpty)
          CalmTimeline(
            top: 24,
            children: [
              TimelineEvent(
                kind: EventKind.pending,
                time: 'Claude',
                title: others.length == 1 ? others.first.title : '${others.length} proposals waiting',
                trailing: 'Review',
                trailingLink: true,
                onTap: () => others.length == 1
                    ? Routes.push(context, ProposalReviewScreen(id: others.first.id!))
                    : Routes.push(context, const ApprovalsInboxScreen()),
              ),
            ],
          ),
        CalmTimeline(top: others.isEmpty ? 30 : 0, children: [for (final e in events) e.$2]),
        if (events.isEmpty) const EmptyState('Nothing logged on this day.', top: 10),
      ],
    );
  }
}
