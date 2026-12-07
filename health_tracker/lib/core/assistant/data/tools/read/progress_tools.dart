import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../utils/exceptions/app_exception.dart';
import '../../../../exercises/data/exercise_repo_impl.dart';
import '../../../../progress/domain/progress_point_entity.dart';
import '../../../../progress/domain/progress_usecases.dart';
import '../../../../sessions/data/session_repo_impl.dart';
import '../../../domain/data_access_policy_entity.dart';
import '../../../domain/tool_call_log_entity.dart';
import '../mcp_tool.dart';

List<McpTool> progressTools(Ref ref) => [
  McpTool(
    name: 'get_progress',
    title: 'Get exercise progress',
    description: 'Per-session series of max weight, volume or estimated 1RM for one exercise, plus personal records.',
    kind: ToolKind.read,
    category: DataCategory.progress,
    inputSchema: const {
      'type': 'object',
      'properties': {
        'exercise_id': {'type': 'integer'},
        'exercise': {'type': 'string', 'description': 'Exercise name, if no id'},
        'metric': {
          'type': 'string',
          'enum': ['max', 'volume', 'e1rm'],
        },
        'range': {
          'type': 'string',
          'enum': ['1W', '1M', '3M', '1Y', 'All'],
        },
      },
    },
    run: (a) async {
      final repo = ref.read(exerciseRepoProvider);
      final id = Args.integer(a, 'exercise_id');
      final ex = id != null
          ? await repo.byId(id)
          : Args.str(a, 'exercise') == null
          ? null
          : await repo.byName(Args.str(a, 'exercise')!);
      if (ex == null) throw const NotFoundException('Exercise not found. Use list_exercises.');
      final metric = ProgressMetric.values.asNameMap()[a['metric']] ?? ProgressMetric.max;
      final range = ProgressRange.values.firstWhere((r) => r.label == a['range'], orElse: () => ProgressRange.m3);
      final p = await GetExerciseProgressUseCase(ref.read(sessionRepoProvider))(
        ex.id!,
        metric,
        from: range.from(DateTime.now()),
      );
      return {
        'exercise': ex.toJson(),
        'metric': metric.name,
        'range': range.label,
        'series': p.points.map((x) => x.toJson()).toList(),
        'personal_records': p.records.take(10).map((r) => r.toJson()).toList(),
      };
    },
  ),
];
