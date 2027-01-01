import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../utils/exceptions/app_exception.dart';
import '../../../../exercises/data/exercise_repo_impl.dart';
import '../../../../progress/domain/exercise_stats_entity.dart';
import '../../../../progress/domain/progress_point_entity.dart';
import '../../../../progress/domain/progress_usecases.dart';
import '../../../../sessions/data/session_repo_impl.dart';
import '../../../domain/data_access_policy_entity.dart';
import '../../../domain/tool_call_log_entity.dart';
import '../ai_tool.dart';

List<AiTool> progressTools(Ref ref) => [
  AiTool(
    name: 'get_progress',
    title: 'Get exercise progress',
    description:
        'One exercise: per-session series of max weight, volume or max reps in a set, all-time records (best set, max '
        'reps, best workout, heaviest weight for at least n reps), totals in the range and personal records over time.',
    kind: ToolKind.read,
    category: DataCategory.progress,
    inputSchema: const {
      'type': 'object',
      'properties': {
        'exercise_id': {'type': 'integer'},
        'exercise': {'type': 'string', 'description': 'Exercise name, if no id'},
        'metric': {
          'type': 'string',
          'enum': ['max', 'volume', 'reps'],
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
      final range = ProgressRange.values.firstWhere((r) => r.id == a['range'], orElse: () => ProgressRange.m3);
      final sets = await ref.read(sessionRepoProvider).setsForExercise(ex.id!);
      final from = range.from(DateTime.now());
      final p = ExerciseProgress.of(sets, metric, from: from);
      return {
        'exercise': ex.toJson(),
        'metric': metric.name,
        'range': range.id,
        'series': p.points.map((x) => x.toJson()).toList(),
        ...ExerciseStats.of(sets, from: from).toJson(),
        'personal_records': p.records.take(10).map((r) => r.toJson()).toList(),
      };
    },
  ),
];
