import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/assistant/domain/handoff_entity.dart';
import '../../core/exercises/state/exercise_provider.dart';
import '../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../core/nutrition/state/daily_log_provider.dart';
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
import 'activity_sheet.dart';

enum TrainTab { workouts, exercises, history }

/// Train tab: saved workouts to start, the exercise library, and the history of
/// logged workouts and activities (F-WO-*, F-NU-04). No schedule, no clock.
class TrainScreen extends ConsumerStatefulWidget {
  const TrainScreen({super.key});

  @override
  ConsumerState<TrainScreen> createState() => _TrainScreenState();
}

class _TrainScreenState extends ConsumerState<TrainScreen> {
  TrainTab _tab = TrainTab.workouts;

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
            TrainTab.workouts => 'Workouts',
            TrainTab.exercises => 'Exercises',
            TrainTab.history => 'History',
          },
          onChanged: (t) => setState(() => _tab = t),
        ),
        right: TextLink('＋ Activity', size: 13, onTap: () => showActivitySheet(context)),
      ),
      children: switch (_tab) {
        TrainTab.workouts => _workouts(context),
        TrainTab.exercises => _exercises(context),
        TrainTab.history => _history(context),
      },
    );
  }

  /// Starts [w] (or an empty workout). A running workout is resumed instead.
  Future<void> _start(Workout? w) async {
    final running = ref.read(runningSessionProvider).value;
    if (running == null) await ref.read(activeSessionProvider.notifier).start(workout: w);
    if (mounted) await Routes.push(context, const ActiveSessionScreen());
  }

  List<Widget> _workouts(BuildContext context) {
    final c = context.c;
    return [
      SectionLabel(
        'Workouts',
        top: 30,
        trailing: TextLink('＋ New', size: 13, onTap: () => Routes.push(context, const WorkoutEditorScreen())),
      ),
      AsyncView(
        ref.watch(workoutsProvider),
        builder: (list) => list.isEmpty
            ? const EmptyState('No workouts yet. Create one, import a routine or ask Claude.', top: 12)
            : Hairlines(
                top: 8,
                children: [
                  for (final w in list)
                    ListRow(
                      title: w.name,
                      subtitle: '${w.exercises.length} exercises · ${w.totalSets} sets',
                      onTap: () => Routes.push(context, WorkoutEditorScreen(workout: w)),
                      trailing: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _start(w),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 16),
                          child: Text('Start', style: AppText.link(c).copyWith(fontSize: 13)),
                        ),
                      ),
                    ),
                ],
              ),
      ),
      Padding(
        padding: const EdgeInsets.only(top: 22),
        child: Wrap(
          spacing: 18,
          runSpacing: 10,
          children: [
            TextLink('Start empty workout', size: 13, onTap: () => _start(null)),
            TextLink('Import a routine →', size: 13, onTap: () => _importRoutine(context)),
            AskClaudeLink(label: 'Ask Claude for a workout →', onTap: () => _askWorkout(context)),
          ],
        ),
      ),
    ];
  }

  Future<void> _askWorkout(BuildContext context) async {
    final req = await promptText(
      context,
      title: 'What should the workout do?',
      hint: 'Upper body, dumbbells only, 5 exercises',
      maxLines: 3,
    );
    if (req == null || req.trim().isEmpty || !context.mounted) return;
    await askClaude(context, ref, HandoffKind.workout, params: {'request': req.trim()});
  }

  /// A routine file (HTML, PDF, photo, …) goes to Claude; it comes back as workout proposals (F-IM-02).
  Future<void> _importRoutine(BuildContext context) async {
    try {
      final src = await ref.read(fileServiceProvider).pickOne();
      if (src == null || !context.mounted) return;
      await askClaude(context, ref, HandoffKind.routine, filePath: src.path, mimeType: src.mimeType);
    } catch (e) {
      if (context.mounted) context.toast(ExceptionMapper.message(e));
    }
  }

  List<Widget> _exercises(BuildContext context) {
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
            ? const EmptyState('No exercises yet. Add one, or import a routine on the Workouts tab.', top: 12)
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

  /// Logged workouts and manual activities, newest day first.
  List<Widget> _history(BuildContext context) {
    final u = ref.watch(unitsProvider);
    final today = Days.today;
    final sessions = (ref.watch(recentSessionsProvider).value ?? const <Session>[]).where((s) => !s.isRunning);
    final activities =
        ref.watch(activitiesRangeProvider((DateTime(today.year - 1, today.month - 1), today))).value ??
        const <ActivityEntry>[];
    final days = <DateTime, List<Widget>>{};
    for (final s in sessions) {
      (days[s.startedAt.dateOnly] ??= []).add(
        ListRow(
          title: s.name,
          subtitle: [
            '${s.sets.length} sets',
            if (s.volume > 0) '${u.fmtWeight(s.volume)} ${u.w}',
            if (s.prCount > 0) '${s.prCount} PR',
          ].join(' · '),
          trailingText: s.kcalBurned == null ? null : u.fmtEnergy(s.kcalBurned!),
          onTap: () => Routes.push(context, SessionSummaryScreen(id: s.id!)),
        ),
      );
    }
    for (final a in activities) {
      (days[a.day.dateOnly] ??= []).add(
        ListRow(
          title: a.name,
          subtitle: 'activity',
          trailingText: u.fmtEnergy(a.kcal),
          onTap: () => showActivitySheet(context, day: a.day),
        ),
      );
    }
    if (days.isEmpty) {
      return const [EmptyState('Nothing logged yet. Start a workout or add an activity.', top: 40)];
    }
    final keys = days.keys.toList()..sort((a, b) => b.compareTo(a));
    return [
      for (final d in keys) ...[
        SectionLabel(d.isToday ? 'Today' : DateFmt.dayLong(d), top: 26),
        Hairlines(top: 6, children: days[d]!),
      ],
    ];
  }
}
