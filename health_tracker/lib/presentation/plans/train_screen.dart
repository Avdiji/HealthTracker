import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/assistant/domain/handoff_entity.dart';
import '../../core/exercises/state/exercise_provider.dart';
import '../../core/plans/domain/plan_entity.dart';
import '../../core/plans/state/active_plan_provider.dart';
import '../../core/sessions/domain/session_entity.dart';
import '../../core/sessions/state/active_session_provider.dart';
import '../../core/sessions/state/session_history_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../core/workouts/domain/workout_entity.dart';
import '../../core/workouts/state/workout_provider.dart';
import '../../services/files/file_service.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../../utils/extensions/date_ext.dart';
import '../common/widgets/assistant_widgets.dart';
import '../common/widgets/widgets.dart';
import '../exercises/exercise_detail_screen.dart';
import '../exercises/exercise_editor_screen.dart';
import '../session/active_session_screen.dart';
import '../session/session_summary_screen.dart';
import '../workouts/workout_editor_screen.dart';
import 'plan_editor_screen.dart';
import 'plan_list_screen.dart';

enum TrainTab { plan, library, history }

/// Train tab: this week's plan, workout templates, exercise library, history (F-WO-*).
class TrainScreen extends ConsumerStatefulWidget {
  const TrainScreen({super.key});

  @override
  ConsumerState<TrainScreen> createState() => _TrainScreenState();
}

class _TrainScreenState extends ConsumerState<TrainScreen> {
  TrainTab _tab = TrainTab.plan;

  @override
  Widget build(BuildContext context) {
    return CalmScaffold(
      embedded: true,
      scroll: true,
      top: TopRow(
        left: Seg<TrainTab>(
          values: TrainTab.values,
          selected: _tab,
          label: (t) => switch (t) {
            TrainTab.plan => 'Plan',
            TrainTab.library => 'Library',
            TrainTab.history => 'History',
          },
          onChanged: (t) => setState(() => _tab = t),
        ),
        right: TextLink('Empty workout', size: 13, onTap: () => _start(null, null)),
      ),
      children: switch (_tab) {
        TrainTab.plan => _plan(context),
        TrainTab.library => _library(context),
        TrainTab.history => _history(context),
      },
    );
  }

  Future<void> _start(Workout? w, int? planId) async {
    final running = ref.read(runningSessionProvider).value;
    if (running == null) await ref.read(activeSessionProvider.notifier).start(workout: w, planId: planId);
    if (mounted) await Routes.push(context, const ActiveSessionScreen());
  }

  List<Widget> _plan(BuildContext context) {
    final c = context.c;
    final plan = ref.watch(activePlanProvider).value;
    final workouts = ref.watch(workoutsProvider).value ?? const <Workout>[];
    final today = Days.today;
    final weekStart = today.weekStart;
    final sessions = ref.watch(sessionsInRangeProvider((weekStart, weekStart.addDays(7)))).value ?? const <Session>[];
    return [
      if (plan == null) ...[
        const ScreenTitle('No active plan', top: 34),
        const SubText('A plan puts workouts on weekdays. You can also just start a template below.'),
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Wrap(
            spacing: 18,
            runSpacing: 10,
            children: [
              TextLink('Create plan', onTap: () => Routes.push(context, const PlanEditorScreen())),
              TextLink('Import a routine →', size: 13, onTap: () => _importRoutine(context)),
              AskClaudeLink(label: 'Ask Claude for a plan →', onTap: () => _askPlan(context)),
            ],
          ),
        ),
      ] else ...[
        GestureDetector(
          onTap: () => Routes.push(context, const PlanListScreen()),
          child: ScreenTitle(plan.name, top: 34, size: 24),
        ),
        SubText(_planLine(plan, today)),
        CalmTimeline(
          top: 22,
          children: [for (var i = 0; i < 7; i++) ..._dayEvents(plan, weekStart.addDays(i), sessions, c)],
        ),
      ],
      SectionLabel(
        'Workouts',
        top: 34,
        trailing: TextLink('＋ New', size: 13, onTap: () => Routes.push(context, const WorkoutEditorScreen())),
      ),
      Hairlines(
        top: 8,
        children: [
          for (final w in workouts)
            ListRow(
              title: w.name,
              subtitle: '${w.exercises.length} exercises · ~${w.estimatedMinutes} min',
              onTap: () => Routes.push(context, WorkoutEditorScreen(workout: w)),
              trailing: GestureDetector(
                onTap: () => _start(w, null),
                child: Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Text('Start', style: AppText.link(c).copyWith(fontSize: 13)),
                ),
              ),
            ),
        ],
      ),
      if (workouts.isEmpty) const EmptyState('No workout templates yet.', top: 12),
    ];
  }

  String _planLine(Plan plan, DateTime today) {
    final w = plan.weekOf(today);
    final parts = [
      if (w != null)
        'Week $w of ${plan.weeks}'
      else if (today.isBefore(plan.startDate))
        'Starts ${DateFmt.dayMonth(plan.startDate)}'
      else
        'Finished',
      plan.weekdaysLabel,
      if (plan.goal.isNotEmpty) plan.goal,
    ];
    return parts.where((p) => p.isNotEmpty).join(' · ');
  }

  List<Widget> _dayEvents(Plan plan, DateTime d, List<Session> sessions, AppColors c) {
    final done = sessions.where((s) => s.startedAt.isSameDay(d) && !s.isRunning).toList();
    final planned = plan.daysOn(d);
    final today = Days.today;
    final out = <Widget>[];
    for (final s in done) {
      out.add(
        TimelineEvent(
          kind: EventKind.done,
          time: '${DateFmt.dayShort(d)} · done${s.prCount > 0 ? ' · ${s.prCount} PR' : ''}',
          title: '${s.name} · ${s.durationMin} min',
          trailing: '✓',
          onTap: () => Routes.push(context, SessionSummaryScreen(id: s.id!)),
        ),
      );
    }
    if (done.isNotEmpty) return out;
    for (final p in planned) {
      final isToday = d.isSameDay(today);
      final past = d.isBefore(today);
      out.add(
        TimelineEvent(
          kind: isToday ? EventKind.now : EventKind.future,
          time:
              '${DateFmt.dayShort(d)}${p.timeOfDay == null ? '' : ' · ${DateFmt.minutesOfDay(p.timeOfDay!)}'}${past
                  ? ' · missed'
                  : isToday
                  ? ' · today'
                  : ''}',
          timeColor: past ? c.warn : null,
          title: '${p.workout.name} · ~${p.workout.estimatedMinutes} min',
          trailing: isToday || past ? 'Start →' : null,
          trailingLink: true,
          onTap: () => isToday || past
              ? _start(p.workout, plan.id)
              : Routes.push(context, WorkoutEditorScreen(workout: p.workout)),
        ),
      );
    }
    return out;
  }

  Future<void> _askPlan(BuildContext context) async {
    final req = await promptText(
      context,
      title: 'What should the plan do?',
      hint: '4 days, strength + some cardio, 60 min',
      maxLines: 3,
    );
    if (req == null || req.trim().isEmpty || !context.mounted) return;
    await askClaude(context, ref, HandoffKind.plan, params: {'request': req.trim()});
  }

  /// A routine file (HTML, PDF, photo, …) goes to Claude; it comes back as a plan proposal (F-IM-02).
  Future<void> _importRoutine(BuildContext context) async {
    try {
      final src = await ref.read(fileServiceProvider).pickOne();
      if (src == null || !context.mounted) return;
      await askClaude(context, ref, HandoffKind.routine, filePath: src.path, mimeType: src.mimeType);
    } catch (e) {
      if (context.mounted) context.toast(ExceptionMapper.message(e));
    }
  }

  List<Widget> _library(BuildContext context) {
    final u = ref.watch(unitsProvider);
    final best = ref.watch(bestSetsProvider).value ?? const {};
    return [
      SectionLabel(
        'Exercises',
        top: 30,
        trailing: TextLink('＋ New', size: 13, onTap: () => Routes.push(context, const ExerciseEditorScreen())),
      ),
      AsyncView(
        ref.watch(exercisesProvider),
        builder: (list) => list.isEmpty
            ? const EmptyState('No exercises yet. Add one, or import a routine on the Plan tab.', top: 12)
            : Hairlines(
                top: 8,
                children: [
                  for (final e in list)
                    ListRow(
                      title: e.name,
                      subtitle: e.subtitle,
                      trailingText: best[e.id]?.label(w: u.fmtWeight, unit: u.w),
                      onTap: () => Routes.push(context, ExerciseDetailScreen(exercise: e)),
                    ),
                ],
              ),
      ),
    ];
  }

  List<Widget> _history(BuildContext context) {
    final u = ref.watch(unitsProvider);
    return [
      const SizedBox(height: 20),
      AsyncView(
        ref.watch(recentSessionsProvider),
        builder: (list) {
          final done = list.where((s) => !s.isRunning).toList();
          if (done.isEmpty) return const EmptyState('No workouts logged yet.');
          return Hairlines(
            children: [
              for (final s in done)
                ListRow(
                  title: s.name,
                  subtitle: [
                    DateFmt.dayLong(s.startedAt),
                    '${s.durationMin} min',
                    if (s.volume > 0) '${u.fmtWeight(s.volume)} ${u.w}',
                    if (s.prCount > 0) '${s.prCount} PR',
                  ].join(' · '),
                  trailingText: s.kcalBurned == null ? null : u.fmtEnergy(s.kcalBurned!),
                  onTap: () => Routes.push(context, SessionSummaryScreen(id: s.id!)),
                ),
            ],
          );
        },
      ),
    ];
  }
}
