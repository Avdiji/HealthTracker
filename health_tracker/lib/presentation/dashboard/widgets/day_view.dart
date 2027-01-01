import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/routes.dart';
import '../../../config/theme.dart';
import '../../../core/approvals/domain/proposal_entity.dart';
import '../../../core/approvals/state/pending_proposals_provider.dart';
import '../../../core/assistant/domain/ai_task_entity.dart';
import '../../../core/assistant/state/assistant_provider.dart';
import '../../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../../core/nutrition/state/daily_log_provider.dart';
import '../../../core/schedule/domain/schedule_entity.dart';
import '../../../core/schedule/state/schedule_provider.dart';
import '../../../core/sessions/state/active_session_provider.dart';
import '../../../core/sessions/state/session_history_provider.dart';
import '../../../core/settings/state/settings_provider.dart';
import '../../../core/training_check/domain/training_check_entity.dart';
import '../../../core/training_check/state/training_check_provider.dart';
import '../../../l10n/proposal_text.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../../utils/extensions/num_ext.dart';
import '../../approvals/approvals_inbox_screen.dart';
import '../../approvals/proposal_review_screen.dart';
import '../../assistant/ask_ai_screen.dart';
import '../../common/widgets/assistant_widgets.dart';
import '../../common/widgets/widgets.dart';
import '../../nutrition/add_food_screen.dart';
import '../../nutrition/widgets/meal_sheet.dart';
import '../../session/active_session_screen.dart';
import '../../session/log_editor_screen.dart';
import '../../session/session_summary_screen.dart';
import '../../workouts/planned_actions.dart';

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
    final running = ref.watch(runningSessionProvider).value;

    final events = <(int, Widget)>[];

    // Planned workouts are proposed on top until they are done, skipped or moved (F-WO-10, F-WO-12).
    final today = Days.today;
    final planned = [
      if (day.isSameDay(today))
        for (final p in ref.watch(scheduleProvider).value?.open(today) ?? const <PlannedWorkout>[])
          if (running == null || running.workoutId != p.workoutId) p,
    ];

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
            time: '${t ?? DateFmt.time(p.createdAt)} · ${meal.label} · ${l10n.fromAiInline}',
            title: p.dishTitle,
            trailing: l10n.review,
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
      } else if (mealProposals.isEmpty) {
        events.add((
          meal.defaultMinutes,
          TimelineEvent(
            kind: EventKind.future,
            time: meal.label,
            title: l10n.addFood,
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
          time:
              '${DateFmt.time(ses.startedAt)} · ${ses.isSingleExercise ? l10n.exercise : l10n.workout}${ses.prCount > 0 ? ' · ${l10n.prCount(ses.prCount)}' : ''}',
          title: '${ses.displayName} · ${l10n.setsCount(ses.sets.length)}',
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
          time: '${DateFmt.time(running.startedAt)} · ${l10n.now}',
          title: running.displayName,
          trailing: l10n.resumeArrow,
          trailingLink: true,
          onTap: () => Routes.push(context, const ActiveSessionScreen()),
        ),
      ));
    }

    // Always there, last: unlike a meal, a logged workout has no sheet to add another one from (F-WO-15, F-WO-16).
    if (!day.isAfter(today)) {
      events.add((
        Duration.minutesPerDay,
        TimelineEvent(
          kind: EventKind.future,
          time: l10n.workout,
          title: l10n.logWorkout,
          trailing: '＋',
          onTap: () => logWorkout(context, ref, day: day),
        ),
      ));
      // A minute later, so it always comes after the workout.
      events.add((
        Duration.minutesPerDay + 1,
        TimelineEvent(
          kind: EventKind.future,
          time: l10n.exercise,
          title: l10n.logExercise,
          trailing: '＋',
          onTap: () => logExercise(context, ref, day: day),
        ),
      ));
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
          HeroLabel([l10n.eatenUnit(u.e)], right: [l10n.gramsProtein('${eaten.protein.round()}')]),
        ] else ...[
          HeroNumber(left! >= 0 ? u.fmtEnergy(left) : '−${u.fmtEnergy(-left)}', color: left < 0 ? c.amber : null),
          HeroLabel(
            [left >= 0 ? l10n.unitLeftOf(u.e, u.fmtEnergy(goal.kcal)) : l10n.unitOver(u.e, u.fmtEnergy(goal.kcal))],
            right: [Bold('${eaten.protein.round()}'), ' / ${l10n.gramsProtein('${goal.protein.round()}')}'],
          ),
          HairlineProgress(eaten.kcal / goal.kcal, color: left < 0 ? c.amber : null),
        ],
        if (s.out != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.burnedBalance(u.fmtEnergy(s.out!.total), u.energyOut(s.balance!).signedGrouped),
              style: AppText.tiny(c),
            ),
          ),
        if (others.isNotEmpty)
          CalmTimeline(
            top: 24,
            children: [
              TimelineEvent(
                kind: EventKind.pending,
                time: l10n.ai,
                title: others.length == 1 ? others.first.displayTitle : l10n.proposalsWaiting(others.length),
                trailing: l10n.review,
                trailingLink: true,
                onTap: () => others.length == 1
                    ? Routes.push(context, ProposalReviewScreen(id: others.first.id!))
                    : Routes.push(context, const ApprovalsInboxScreen()),
              ),
            ],
          ),
        CalmTimeline(
          top: others.isEmpty ? 30 : 0,
          children: [
            for (final p in planned) PlannedEvent(p, canStart: running == null),
            for (final e in events) e.$2,
          ],
        ),
        if (ref.watch(assistantAvailableProvider))
          ActionBar(top: 22, vertical: true, [
            ActionBarItem('◎', l10n.askAi, () => Routes.push(context, const AskAiScreen())),
            if (day.isSameDay(today)) ActionBarItem('↗', l10n.checkTraining, () => _checkProgress(context, ref)),
          ]),
      ],
    );
  }

  /// The AI goes through the logged workouts and the intake targets and proposes what should change (F-WO-14).
  Future<void> _checkProgress(BuildContext context, WidgetRef ref) async {
    final enough = await ref.read(hasTrainingDataProvider)();
    if (!context.mounted) return;
    if (!enough) {
      context.toast(l10n.checkTrainingTooEarly(TrainingCheck.minSessions));
      return;
    }
    final params = await ref.read(trainingCheckParamsProvider)();
    if (!context.mounted) return;
    await askAi(context, ref, AiTaskKind.trainingCheck, label: l10n.checkTrainingRequest, params: params);
  }
}
