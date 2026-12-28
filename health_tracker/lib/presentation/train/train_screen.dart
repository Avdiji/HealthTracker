import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../core/assistant/domain/handoff_entity.dart';
import '../../core/assistant/state/assistant_connection_provider.dart';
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
import '../exercises/widgets/exercise_library.dart';
import '../session/active_session_screen.dart';
import '../session/session_summary_screen.dart';
import '../workouts/workout_editor_screen.dart';
import 'activity_sheet.dart';
import 'widgets/workout_views.dart';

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
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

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
    final running = ref.watch(runningSessionProvider).value;
    final lastDone = ref.watch(workoutLastDoneProvider);
    void edit(Workout w) => Routes.push(context, WorkoutEditorScreen(workout: w));
    return [
      AsyncView(
        ref.watch(workoutsProvider),
        builder: (list) {
          final featured = running == null ? _featured(list, lastDone) : null;
          final rest = list.where((w) => w.id != featured?.id).toList();
          final done = lastDone[featured?.id];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (running != null)
                WorkoutHero(
                  caption: 'Running now',
                  title: running.name,
                  subtitle: '${running.sets.length} ${running.sets.length == 1 ? 'set' : 'sets'} logged',
                  action: 'Resume',
                  onAction: () => _start(null),
                )
              else if (featured != null)
                WorkoutHero(
                  caption: done == null ? 'Ready to start' : 'Last workout · ${DateFmt.relativeDays(done)}',
                  title: featured.name,
                  subtitle: exerciseNames(featured, max: 4),
                  workout: featured,
                  action: 'Start',
                  onAction: () => _start(featured),
                  onTap: () => edit(featured),
                ),
              SectionLabel(
                featured != null && rest.isNotEmpty ? 'More workouts' : 'Workouts',
                top: 30,
                trailing: TextLink('＋ New', size: 13, onTap: () => Routes.push(context, const WorkoutEditorScreen())),
              ),
              if (list.isEmpty)
                const EmptyState('No workouts yet. Create one, import a routine or ask Claude.', top: 12),
              if (rest.isNotEmpty)
                Hairlines(
                  top: 6,
                  children: [
                    for (final w in rest)
                      WorkoutRow(
                        workout: w,
                        lastDone: lastDone[w.id],
                        onTap: () => edit(w),
                        onStart: running == null ? () => _start(w) : null,
                      ),
                  ],
                ),
            ],
          );
        },
      ),
      ActionBar(top: 30, [
        if (running == null) ActionBarItem('▷', 'Start empty', () => _start(null)),
        ActionBarItem('↓', 'Import routine', () => _importRoutine(context)),
        if (ref.watch(assistantAvailableProvider)) ActionBarItem('◎', 'Ask Claude', () => _askWorkout(context)),
      ]),
    ];
  }

  /// The workout done last, else the first one.
  Workout? _featured(List<Workout> list, Map<int, DateTime> lastDone) {
    final done = list.where((w) => lastDone[w.id] != null).toList()
      ..sort((a, b) => lastDone[b.id]!.compareTo(lastDone[a.id]!));
    return done.firstOrNull ?? list.firstOrNull;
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

  List<Widget> _exercises(BuildContext context) => [
    SectionLabel(
      'Exercises',
      top: 30,
      trailing: TextLink('＋ New', size: 13, onTap: () => Routes.push(context, const ExerciseEditorScreen())),
    ),
    ExerciseLibrary(
      search: _search,
      onTap: (e) => Routes.push(context, ExerciseDetailScreen(exercise: e)),
    ),
  ];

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
