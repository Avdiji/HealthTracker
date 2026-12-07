import '../../../config/constants.dart';
import '../../settings/domain/user_profile_entity.dart';
import 'nutrition_goal_entity.dart';

/// Suggested targets plus the line that explains them.
final class TargetSuggestion {
  const TargetSuggestion({required this.goal, required this.bmr, required this.tdee, required this.adjustment});
  final NutritionGoal goal;
  final double bmr;
  final double tdee;

  /// Negative for a cut, positive for a bulk.
  final double adjustment;
}

/// BMR (Mifflin-St Jeor), TDEE, goal adjustment and workout burn (F-NU-09, F-WO-06).
abstract final class EnergyCalculator {
  static double bmr({required double weightKg, required double heightCm, required int age, required Sex sex}) =>
      10 * weightKg + 6.25 * heightCm - 5 * age + (sex == Sex.male ? 5 : -161);

  static double bmrFor(UserProfile p, {double? weightKg, DateTime? at}) =>
      bmr(weightKg: weightKg ?? p.weightKg, heightCm: p.heightCm, age: p.ageAt(at ?? DateTime.now()), sex: p.sex);

  static double tdee(double bmr, ActivityLevel activity) => bmr * activity.factor;

  /// kcal per day added (bulk) or removed (cut) for the chosen weekly rate.
  static double goalAdjustment(GoalType goal, double rateKgPerWeek) => switch (goal) {
    GoalType.cut => -rateKgPerWeek * AppConstants.kcalPerKgBodyFat / 7,
    GoalType.bulk => rateKgPerWeek * AppConstants.kcalPerKgBodyFat / 7,
    GoalType.maintain => 0,
  };

  static double proteinPerKg(GoalType goal) => switch (goal) {
    GoalType.cut => AppConstants.proteinPerKgCut,
    GoalType.maintain => AppConstants.proteinPerKgMaintain,
    GoalType.bulk => AppConstants.proteinPerKgBulk,
  };

  /// Calculator default for the intake targets (F-NU-03 prefill).
  static TargetSuggestion suggest(UserProfile p, {double? weightKg}) {
    final w = weightKg ?? p.weightKg;
    final b = bmrFor(p, weightKg: w);
    final t = tdee(b, p.activity);
    final adj = goalAdjustment(p.goal, p.rateKgPerWeek);
    final kcal = _round(t + adj, 50);
    final protein = _round(w * proteinPerKg(p.goal), 5);
    final fat = w * AppConstants.fatPerKg;
    final carbs = _round(((kcal - protein * 4 - fat * 9) / 4).clamp(50, 1000), 10);
    return TargetSuggestion(
      goal: NutritionGoal(kcal: kcal, protein: protein, carbs: carbs),
      bmr: b,
      tdee: t,
      adjustment: adj,
    );
  }

  /// Everyday burn without workouts: BMR × activity factor.
  static double dailyBurn(UserProfile p, {double? weightKg, DateTime? at}) =>
      tdee(bmrFor(p, weightKg: weightKg, at: at), p.activity);

  /// MET values for workout estimates.
  static const metStrength = 5.0;
  static const metCardio = 7.5;

  /// Work per logged set, the pause after it included. Sessions are estimated from sets, not from time.
  static const minutesPerSet = 2.5;

  /// Pace assumed for distance sets (km).
  static const minutesPerKm = 6.0;

  /// MET-based burn personalised through the BMR: 1 MET ≈ BMR / 24 per hour.
  /// Only the extra over resting is counted (MET − 1), because BMR is already in the daily burn.
  static double workoutKcal({required double bmr, required double minutes, required double met}) =>
      (met - 1) * bmr / 24 * minutes / 60;

  static double _round(double v, double step) => (v / step).round() * step;
}
