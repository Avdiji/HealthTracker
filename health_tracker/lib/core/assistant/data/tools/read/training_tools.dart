import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../utils/extensions/date_ext.dart';
import '../../../../exercises/data/exercise_repo_impl.dart';
import '../../../../schedule/data/schedule_repo_impl.dart';
import '../../../../schedule/domain/workout_plan_entity.dart';
import '../../../../sessions/data/session_repo_impl.dart';
import '../../../../sessions/domain/session_usecases.dart';
import '../../../../workouts/data/workout_repo_impl.dart';
import '../../../domain/data_access_policy_entity.dart';
import '../../../domain/tool_call_log_entity.dart';
import '../ai_tool.dart';

List<AiTool> trainingTools(Ref ref) => [
  AiTool(
    name: 'list_exercises',
    title: 'List exercises',
    description: 'The user\'s exercise library. Use the ids when proposing workouts or session logs.',
    kind: ToolKind.read,
    category: DataCategory.training,
    inputSchema: const {
      'type': 'object',
      'properties': {
        'query': {'type': 'string', 'description': 'Optional name filter'},
      },
    },
    run: (a) async {
      final q = Args.str(a, 'query')?.toLowerCase();
      final all = await ref.read(exerciseRepoProvider).getAll();
      return {
        'exercises': [
          for (final e in all)
            if (q == null || e.name.toLowerCase().contains(q)) e.toJson(),
        ],
      };
    },
  ),
  AiTool(
    name: 'list_workouts',
    title: 'List workouts',
    description:
        'Saved workouts with their exercises, targets and plan (when they are due), the repeating order, and what is '
        'planned for the next 14 days or was missed. "new_target": the targets changed after the exercise was last done '
        'in that workout.',
    kind: ToolKind.read,
    category: DataCategory.training,
    run: (_) async {
      final isNew = IsNewTargetUseCase(ref.read(sessionRepoProvider));
      final workouts = await ref.read(workoutRepoProvider).getAll();
      final s = await ref.read(scheduleRepoProvider).get();
      final today = Days.today, to = today.addDays(13);
      final order = s.currentOrder(today);
      return {
        'workouts': [
          for (final w in workouts)
            {
              ...w.toJson(),
              'exercises': [
                for (final e in w.exercises) {...e.toJson(), if (await isNew(w.id!, e)) 'new_target': true},
              ],
              'plan': switch (s.planOf(w.id!, today)) {
                WorkoutOrder() => {'type': 'order'},
                final p => p?.toJson(),
              },
            },
        ],
        if (order != null) ...{
          'order': order.toJson()['order'],
          'next_in_order': {...order.nextSlot.toJson(), 'day': order.nextDay.dayKey},
        },
        'missed': [
          for (final p in s.open(today))
            if (p.isMissed(today)) {'workout_id': p.workoutId, 'name': p.name, 'day': p.day.dayKey},
        ],
        'planned': [
          for (final p in s.upcoming(today, to, today: today))
            if (!p.inOrder) {'workout_id': p.workoutId, 'name': p.name, 'day': p.day.dayKey},
          for (final (day, slot) in s.orderPreview(to, today: today))
            if (!slot.isRest && !day.isBefore(today)) {...slot.toJson(), 'day': day.dayKey},
        ],
      };
    },
  ),
  AiTool(
    name: 'list_sessions',
    title: 'List logged workouts',
    description: 'Logged workouts with all sets in a date range (default: last 14 days).',
    kind: ToolKind.read,
    category: DataCategory.training,
    inputSchema: Args.rangeSchema,
    run: (a) async {
      final to = (Args.date(a, 'to') ?? Days.today).dateOnly.addDays(1);
      final from = (Args.date(a, 'from') ?? to.addDays(-14)).dateOnly;
      final list = await ref.read(sessionRepoProvider).getRange(from, to);
      return {'sessions': list.where((s) => !s.isRunning).map((s) => s.toJson()).toList()};
    },
  ),
];
