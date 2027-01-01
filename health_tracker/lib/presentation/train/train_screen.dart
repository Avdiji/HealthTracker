import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../core/assistant/domain/ai_task_entity.dart';
import '../../core/assistant/state/assistant_provider.dart';
import '../../core/schedule/domain/schedule_entity.dart';
import '../../core/schedule/state/schedule_provider.dart';
import '../../core/sessions/state/active_session_provider.dart';
import '../../core/sessions/state/session_history_provider.dart';
import '../../core/workouts/domain/workout_entity.dart';
import '../../core/workouts/state/workout_provider.dart';
import '../../services/files/file_service.dart';
import '../../utils/exceptions/app_exception.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../../utils/extensions/date_ext.dart';
import '../common/widgets/assistant_widgets.dart';
import '../common/widgets/widgets.dart';
import '../exercises/exercise_detail_screen.dart';
import '../exercises/exercise_editor_screen.dart';
import '../exercises/widgets/exercise_library.dart';
import '../session/active_session_screen.dart';
import '../workouts/workout_editor_screen.dart';
import 'activity_sheet.dart';
import 'widgets/history_view.dart';
import 'widgets/workout_views.dart';

enum TrainTab { workouts, exercises, history }

final class TrainTabNotifier extends Notifier<TrainTab> {
  @override
  TrainTab build() => TrainTab.workouts;
  void show(TrainTab t) => state = t;
}

/// The part of the Train tab that is open; widgets open one of them.
final trainTabProvider = NotifierProvider<TrainTabNotifier, TrainTab>(TrainTabNotifier.new);

/// Train tab: saved workouts to start, the exercise library, and the history of
/// logged workouts and activities (F-WO-*, F-NU-04). The planned workout comes first. No clock.
class TrainScreen extends ConsumerStatefulWidget {
  const TrainScreen({super.key});

  @override
  ConsumerState<TrainScreen> createState() => _TrainScreenState();
}

class _TrainScreenState extends ConsumerState<TrainScreen> {
  TrainTab get _tab => ref.read(trainTabProvider);
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(trainTabProvider);
    return CalmScaffold(
      embedded: true,
      scroll: true,
      top: TopRow(
        left: Seg<TrainTab>(
          values: TrainTab.values,
          selected: _tab,
          label: (t) => switch (t) {
            TrainTab.workouts => l10n.workouts,
            TrainTab.exercises => l10n.exercises,
            TrainTab.history => l10n.history,
          },
          onChanged: ref.read(trainTabProvider.notifier).show,
        ),
        right: TextLink('＋ ${l10n.activity}', size: 13, onTap: () => showActivitySheet(context)),
      ),
      children: switch (_tab) {
        TrainTab.workouts => _workouts(context),
        TrainTab.exercises => _exercises(context),
        TrainTab.history => const [HistoryView()],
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
    final aiReady = ref.watch(assistantAvailableProvider);
    final running = ref.watch(runningSessionProvider).value;
    final lastDone = ref.watch(workoutLastDoneProvider);
    final today = Days.today;
    final schedule = ref.watch(scheduleProvider).value;
    // Due today wins over missed.
    final due = {for (final p in schedule?.open(today) ?? const <PlannedWorkout>[]) p.workoutId: p};
    final planned = schedule?.focus(today);
    void edit(Workout w) => Routes.push(context, WorkoutEditorScreen(workout: w));
    return [
      AsyncView(
        ref.watch(workoutsProvider),
        builder: (list) {
          final featured = running == null ? _featured(list, lastDone, planned) : null;
          final rest = list.where((w) => w.id != featured?.id).toList();
          final done = lastDone[featured?.id];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (running != null)
                WorkoutHero(
                  caption: l10n.runningNow,
                  title: running.displayName,
                  subtitle: l10n.setsLogged(running.sets.length),
                  action: l10n.resume,
                  onAction: () => _start(null),
                )
              else if (featured != null)
                WorkoutHero(
                  caption: switch (planned) {
                    final p? when p.workoutId == featured.id =>
                      p.isMissed(today)
                          ? l10n.missedOn(DateFmt.dayLong(p.day))
                          : p.day.isSameDay(today)
                          ? l10n.plannedToday
                          : l10n.nextPlannedOn(DateFmt.dayLong(p.day)),
                    _ => done == null ? l10n.readyToStart : l10n.lastWorkoutWhen(DateFmt.relativeDays(done)),
                  },
                  title: featured.name,
                  subtitle: exerciseNames(featured, max: 4),
                  workout: featured,
                  action: l10n.start,
                  onAction: () => _start(featured),
                  onTap: () => edit(featured),
                ),
              SectionLabel(
                featured != null && rest.isNotEmpty ? l10n.moreWorkouts : l10n.workouts,
                top: 30,
                trailing: TextLink(
                  '＋ ${l10n.newItem}',
                  size: 13,
                  onTap: () => Routes.push(context, const WorkoutEditorScreen()),
                ),
              ),
              if (list.isEmpty) EmptyState(aiReady ? l10n.noWorkoutsYet : l10n.noWorkoutsYetNoAi, top: 12),
              if (rest.isNotEmpty)
                Hairlines(
                  top: 6,
                  children: [
                    for (final w in rest)
                      WorkoutRow(
                        workout: w,
                        lastDone: lastDone[w.id],
                        plan: due[w.id],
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
        if (running == null) ActionBarItem('▷', l10n.startEmpty, () => _start(null)),
        ActionBarItem('↓', l10n.importRoutine, aiReady ? () => _importRoutine(context) : null),
        if (aiReady) ActionBarItem('◎', l10n.askAi, () => _askWorkout(context)),
      ]),
    ];
  }

  /// The [planned] workout; without any plans the one done last, else the first one.
  Workout? _featured(List<Workout> list, Map<int, DateTime> lastDone, PlannedWorkout? planned) {
    final due = list.where((w) => w.id == planned?.workoutId).firstOrNull;
    if (due != null) return due;
    final done = list.where((w) => lastDone[w.id] != null).toList()
      ..sort((a, b) => lastDone[b.id]!.compareTo(lastDone[a.id]!));
    return done.firstOrNull ?? list.firstOrNull;
  }

  Future<void> _askWorkout(BuildContext context) async {
    final req = await promptText(
      context,
      title: l10n.whatShouldWorkoutDo,
      hint: l10n.workoutRequestHint,
      maxLines: 3,
      dictation: true,
    );
    if (req == null || req.trim().isEmpty || !context.mounted) return;
    await askAi(context, ref, AiTaskKind.workout, label: req.trim(), params: {'request': req.trim()});
  }

  /// A routine file (HTML, PDF, photo, …) is read by the AI; it comes back as workout proposals (F-IM-02).
  Future<void> _importRoutine(BuildContext context) async {
    try {
      final src = await ref.read(fileServiceProvider).pickOne();
      if (src == null || !context.mounted) return;
      if (src.path == null) {
        throw ImportException('${src.name} could not be read.', code: ErrorCode.namedFileUnreadable, args: [src.name]);
      }
      await askAi(
        context,
        ref,
        AiTaskKind.routine,
        label: l10n.importNamed(src.name),
        filePath: src.path,
        fileName: src.name,
      );
    } catch (e) {
      if (context.mounted) context.toast(ExceptionMapper.message(e));
    }
  }

  List<Widget> _exercises(BuildContext context) => [
    SectionLabel(
      l10n.exercises,
      top: 30,
      trailing: TextLink(
        '＋ ${l10n.newItem}',
        size: 13,
        onTap: () => Routes.push(context, const ExerciseEditorScreen()),
      ),
    ),
    ExerciseLibrary(
      search: _search,
      onTap: (e) => Routes.push(context, ExerciseDetailScreen(exercise: e)),
    ),
  ];
}
