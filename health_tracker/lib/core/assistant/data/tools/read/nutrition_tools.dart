import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../utils/extensions/date_ext.dart';
import '../../../../body/data/body_repo_impl.dart';
import '../../../../dishes/data/dish_repo_impl.dart';
import '../../../../foods/data/food_repo_impl.dart';
import '../../../../foods/domain/food_entity.dart';
import '../../../../nutrition/data/nutrition_repo_impl.dart';
import '../../../../nutrition/domain/nutrition_usecases.dart';
import '../../../../sessions/data/session_repo_impl.dart';
import '../../../../settings/data/settings_repo_impl.dart';
import '../../../domain/data_access_policy_entity.dart';
import '../../../domain/tool_call_log_entity.dart';
import '../mcp_tool.dart';

List<McpTool> nutritionTools(Ref ref) {
  (DateTime, DateTime) range(Map<String, dynamic> a, int defaultDays) {
    final to = (Args.date(a, 'to') ?? Days.today).dateOnly;
    final from = (Args.date(a, 'from') ?? to.addDays(1 - defaultDays)).dateOnly;
    return (from, to);
  }

  return [
    McpTool(
      name: 'get_nutrition_log',
      title: 'Get food log',
      description: 'Food log entries per day with totals (default: today).',
      kind: ToolKind.read,
      category: DataCategory.nutrition,
      inputSchema: Args.rangeSchema,
      run: (a) async {
        final (from, to) = range(a, 1);
        final entries = await ref.read(nutritionRepoProvider).getRange(from, to);
        return {
          'days': [
            for (final d in Days.range(from, to))
              () {
                final e = entries.where((x) => x.day.isSameDay(d)).toList();
                return {
                  'day': d.dayKey,
                  'totals': Macros.sumOf(e.map((x) => x.macros)).toJson(),
                  'entries': e.map((x) => x.toJson()).toList(),
                };
              }(),
          ],
        };
      },
    ),
    McpTool(
      name: 'get_energy_balance',
      title: 'Get energy balance',
      description: 'Per day: kcal eaten vs burned (BMR + everyday activity + workouts + manual activities) and targets. Default: last 7 days.',
      kind: ToolKind.read,
      category: DataCategory.nutrition,
      inputSchema: Args.rangeSchema,
      run: (a) async {
        final (from, to) = range(a, 7);
        final summaries = const BuildDailySummariesUseCase()(
          days: Days.range(from, to),
          entries: await ref.read(nutritionRepoProvider).getRange(from, to),
          goal: await ref.read(nutritionRepoProvider).getGoal(),
          profile: await ref.read(settingsRepoProvider).getProfile(),
          body: await ref.read(bodyRepoProvider).getRange(DateTime(2000), to),
          sessions: await ref.read(sessionRepoProvider).getRange(from, to.addDays(1)),
          activities: await ref.read(nutritionRepoProvider).getActivities(from, to),
        );
        return {'days': summaries.map((s) => s.toJson()).toList()};
      },
    ),
    McpTool(
      name: 'search_foods',
      title: 'Search foods',
      description: 'Find the user\'s foods and dishes by name. Use the ids to match meal items and dish ingredients.',
      kind: ToolKind.read,
      category: DataCategory.nutrition,
      inputSchema: const {
        'type': 'object',
        'required': ['query'],
        'properties': {
          'query': {'type': 'string'},
        },
      },
      run: (a) async {
        final q = Args.str(a, 'query') ?? '';
        return {
          'foods': (await ref.read(foodRepoProvider).search(q, limit: 20)).map((f) => f.toJson()).toList(),
          'dishes': (await ref.read(dishRepoProvider).search(q)).map((d) => d.toJson()).toList(),
        };
      },
    ),
    McpTool(
      name: 'list_dishes',
      title: 'List dishes',
      description: 'Saved dishes with ingredients and macros per serving.',
      kind: ToolKind.read,
      category: DataCategory.nutrition,
      run: (_) async => {'dishes': (await ref.read(dishRepoProvider).getAll()).map((d) => d.toJson()).toList()},
    ),
  ];
}
