import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/state/profile_provider.dart';
import '../data/nutrition_repo_impl.dart';
import '../domain/energy_calculator.dart';
import '../domain/nutrition_goal_entity.dart';
import '../domain/nutrition_usecases.dart';

final nutritionGoalProvider = StreamProvider<NutritionGoal?>((ref) => ref.watch(nutritionRepoProvider).watchGoal());

/// Calculator suggestion for the current profile and weight (F-NU-09).
final targetSuggestionProvider = Provider<TargetSuggestion?>((ref) {
  final p = ref.watch(profileProvider).value;
  if (p == null) return null;
  return EnergyCalculator.suggest(p, weightKg: ref.watch(currentWeightProvider));
});

final saveGoalProvider = Provider((ref) => SaveGoalUseCase(ref.watch(nutritionRepoProvider)));
