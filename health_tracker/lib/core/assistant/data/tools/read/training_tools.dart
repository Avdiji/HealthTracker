import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../utils/extensions/date_ext.dart';
import '../../../../exercises/data/exercise_repo_impl.dart';
import '../../../../sessions/data/session_repo_impl.dart';
import '../../../../workouts/data/workout_repo_impl.dart';
import '../../../domain/data_access_policy_entity.dart';
import '../../../domain/tool_call_log_entity.dart';
import '../mcp_tool.dart';

List<McpTool> trainingTools(Ref ref) => [
  McpTool(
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
  McpTool(
    name: 'list_workouts',
    title: 'List workouts',
    description: 'Saved workouts with their exercises and targets.',
    kind: ToolKind.read,
    category: DataCategory.training,
    run: (_) async => {'workouts': (await ref.read(workoutRepoProvider).getAll()).map((w) => w.toJson()).toList()},
  ),
  McpTool(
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
