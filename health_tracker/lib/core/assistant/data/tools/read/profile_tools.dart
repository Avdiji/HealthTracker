import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../body/data/body_repo_impl.dart';
import '../../../../nutrition/data/nutrition_repo_impl.dart';
import '../../../../nutrition/domain/energy_calculator.dart';
import '../../../../settings/data/settings_repo_impl.dart';
import '../../../domain/data_access_policy_entity.dart';
import '../../../domain/tool_call_log_entity.dart';
import '../ai_tool.dart';

List<AiTool> profileTools(Ref ref) => [
  AiTool(
    name: 'get_profile',
    title: 'Get profile',
    description:
        'Age, sex, height, current weight, activity level, goal (cut/maintain/bulk, target weight, rate) and BMR.',
    kind: ToolKind.read,
    category: DataCategory.profile,
    run: (_) async {
      final p = await ref.read(settingsRepoProvider).getProfile();
      if (p == null) return {'profile': null, 'note': 'The user has not finished onboarding yet.'};
      final w = (await ref.read(bodyRepoProvider).latestWeight())?.weight ?? p.weightKg;
      return {
        ...p.toJson(),
        'age': p.age,
        'current_weight_kg': w,
        'bmr_kcal': EnergyCalculator.bmrFor(p, weightKg: w).round(),
        'daily_burn_without_workouts_kcal': EnergyCalculator.dailyBurn(p, weightKg: w).round(),
      };
    },
  ),
  AiTool(
    name: 'get_intake_targets',
    title: 'Get intake targets',
    description: 'Current daily kcal / protein / carbs targets, when they were set (changed_at), and the calculator suggestion (Mifflin-St Jeor).',
    kind: ToolKind.read,
    category: DataCategory.profile,
    run: (_) async {
      final goal = await ref.read(nutritionRepoProvider).getGoal();
      final p = await ref.read(settingsRepoProvider).getProfile();
      final w = (await ref.read(bodyRepoProvider).latestWeight())?.weight;
      final s = p == null ? null : EnergyCalculator.suggest(p, weightKg: w);
      return {
        'targets': goal?.toJson(),
        if (s != null)
          'calculator_suggestion': {
            ...s.goal.toJson(),
            'bmr': s.bmr.round(),
            'tdee': s.tdee.round(),
            'goal_adjustment': s.adjustment.round(),
          },
      };
    },
  ),
];
