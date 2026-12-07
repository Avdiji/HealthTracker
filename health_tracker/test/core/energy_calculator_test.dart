import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/nutrition/domain/energy_calculator.dart';
import 'package:health_tracker/core/settings/domain/user_profile_entity.dart';

void main() {
  test('Mifflin-St Jeor BMR', () {
    // 10 × 80 + 6.25 × 180 − 5 × 30 + 5 = 1780
    expect(EnergyCalculator.bmr(weightKg: 80, heightCm: 180, age: 30, sex: Sex.male), closeTo(1780, 0.01));
    // 10 × 60 + 6.25 × 165 − 5 × 30 − 161 = 1320.25
    expect(EnergyCalculator.bmr(weightKg: 60, heightCm: 165, age: 30, sex: Sex.female), closeTo(1320.25, 0.01));
  });

  test('suggestion: cut lowers kcal, protein 2 g/kg, values rounded', () {
    final now = DateTime.now();
    final p = UserProfile(
      birthDate: DateTime(now.year - 30, now.month, now.day),
      sex: Sex.male,
      heightCm: 180,
      weightKg: 80,
      activity: ActivityLevel.moderate,
      goal: GoalType.cut,
      rateKgPerWeek: 0.5,
    );
    final s = EnergyCalculator.suggest(p);
    expect(s.adjustment, closeTo(-550, 0.5));
    expect(s.goal.kcal % 50, 0);
    expect(s.goal.kcal, lessThan(s.tdee));
    expect(s.goal.protein, 160);
  });
}
