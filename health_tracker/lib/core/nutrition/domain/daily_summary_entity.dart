import '../../../config/constants.dart';
import '../../foods/domain/food_entity.dart';
import 'food_log_entry_entity.dart';
import 'nutrition_goal_entity.dart';

enum DayStatus { empty, under, onTarget, over }

/// Energy out for one day (F-NU-04).
final class EnergyOut {
  const EnergyOut({required this.bmr, required this.everyday, required this.workouts, required this.activities});

  final double bmr;

  /// BMR × activity factor − BMR: everyday activity without workouts.
  final double everyday;
  final double workouts;
  final double activities;

  double get total => bmr + everyday + workouts + activities;

  Map<String, dynamic> toJson() => {
    'bmr': bmr.round(),
    'everyday_activity': everyday.round(),
    'workouts': workouts.round(),
    'manual_activities': activities.round(),
    'total': total.round(),
  };
}

final class DailySummary {
  const DailySummary({required this.day, required this.entries, this.goal, this.out});

  final DateTime day;
  final List<FoodLogEntry> entries;
  final NutritionGoal? goal;
  final EnergyOut? out;

  Macros get eaten => Macros.sumOf(entries.map((e) => e.macros));
  Macros mealTotal(Meal m) => Macros.sumOf(entries.where((e) => e.meal == m).map((e) => e.macros));
  double? get kcalLeft => goal == null ? null : goal!.kcal - eaten.kcal;
  double? get balance => out == null ? null : eaten.kcal - out!.total;

  DayStatus get status {
    if (entries.isEmpty) return DayStatus.empty;
    final g = goal;
    if (g == null) return DayStatus.onTarget;
    final r = eaten.kcal / g.kcal;
    if (r > 1 + AppConstants.onTargetTolerance) return DayStatus.over;
    if (r < 1 - AppConstants.onTargetTolerance) return DayStatus.under;
    return DayStatus.onTarget;
  }

  Map<String, dynamic> toJson() => {
    'day': day.toIso8601String().substring(0, 10),
    'eaten': eaten.toJson(),
    if (goal != null) 'targets': goal!.toJson(),
    if (out != null) 'energy_out': out!.toJson(),
    if (balance != null) 'balance_kcal': balance!.round(),
  };
}
