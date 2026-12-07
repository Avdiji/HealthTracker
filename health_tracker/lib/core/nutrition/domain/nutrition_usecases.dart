import '../../../utils/exceptions/app_exception.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../body/domain/body_entry_entity.dart';
import '../../dishes/domain/dish_entity.dart';
import '../../dishes/domain/dish_repo.dart';
import '../../foods/domain/food_entity.dart';
import '../../foods/domain/food_repo.dart';
import '../../sessions/domain/session_entity.dart';
import '../../settings/domain/user_profile_entity.dart';
import 'daily_summary_entity.dart';
import 'energy_calculator.dart';
import 'food_log_entry_entity.dart';
import 'nutrition_goal_entity.dart';
import 'nutrition_repo.dart';

/// Time stamp for a new entry: now when logging for today, else the meal's default time.
DateTime logTimeFor(DateTime day, Meal meal) {
  final now = DateTime.now();
  if (day.isSameDay(now)) return now;
  return day.dateOnly.add(Duration(minutes: meal.defaultMinutes));
}

final class LogFoodUseCase {
  const LogFoodUseCase(this._repo, this._foods);
  final NutritionRepo _repo;
  final FoodRepo _foods;

  Future<int> call({
    required Food food,
    required double grams,
    required Meal meal,
    required DateTime day,
    LogSource source = LogSource.food,
  }) async {
    if (grams <= 0) throw const ValidationException('Enter an amount above 0 g.');
    final id = await _repo.add(
      FoodLogEntry(
        day: day.dateOnly,
        loggedAt: logTimeFor(day, meal),
        meal: meal,
        name: food.name,
        foodId: food.id,
        grams: grams,
        macros: food.forGrams(grams),
        source: source,
      ),
    );
    if (food.id != null) await _foods.markUsed(food.id!);
    return id;
  }
}

final class LogDishUseCase {
  const LogDishUseCase(this._repo, this._dishes);
  final NutritionRepo _repo;
  final DishRepo _dishes;

  Future<int> call({required Dish dish, required double servings, required Meal meal, required DateTime day}) async {
    if (servings <= 0) throw const ValidationException('Enter at least a part of a serving.');
    final id = await _repo.add(
      FoodLogEntry(
        day: day.dateOnly,
        loggedAt: logTimeFor(day, meal),
        meal: meal,
        name: dish.name,
        dishId: dish.id,
        servings: servings,
        grams: dish.gramsPerServing * servings,
        macros: dish.perServing.scale(servings),
        source: LogSource.dish,
      ),
    );
    if (dish.id != null) await _dishes.markUsed(dish.id!);
    return id;
  }
}

/// Raw kcal and macros without creating a food (F-NU-06).
final class QuickAddUseCase {
  const QuickAddUseCase(this._repo);
  final NutritionRepo _repo;

  Future<int> call({
    required double kcal,
    double protein = 0,
    double carbs = 0,
    double fat = 0,
    String note = '',
    required Meal meal,
    required DateTime day,
  }) {
    if (kcal <= 0) throw const ValidationException('Enter the calories.');
    return _repo.add(
      FoodLogEntry(
        day: day.dateOnly,
        loggedAt: logTimeFor(day, meal),
        meal: meal,
        name: note.trim().isEmpty ? 'Quick add' : note.trim(),
        macros: Macros(kcal: kcal, protein: protein, carbs: carbs, fat: fat),
        source: LogSource.quick,
        note: note.trim(),
      ),
    );
  }
}

final class UpdateLogEntryUseCase {
  const UpdateLogEntryUseCase(this._repo);
  final NutritionRepo _repo;

  /// Changes the amount; macros scale with it.
  Future<void> call(FoodLogEntry e, {double? grams, double? servings, Meal? meal}) {
    var f = 1.0;
    if (grams != null && e.grams != null && e.grams! > 0) f = grams / e.grams!;
    if (servings != null && e.servings != null && e.servings! > 0) f = servings / e.servings!;
    return _repo.update(
      e.copyWith(
        meal: meal,
        grams: grams ?? (e.grams == null ? null : e.grams! * f),
        servings: servings,
        macros: e.macros.scale(f),
      ),
    );
  }
}

final class DeleteLogEntryUseCase {
  const DeleteLogEntryUseCase(this._repo);
  final NutritionRepo _repo;

  Future<void> call(int id) => _repo.delete(id);
}

final class SaveGoalUseCase {
  const SaveGoalUseCase(this._repo);
  final NutritionRepo _repo;

  Future<void> call(NutritionGoal goal) {
    if (goal.kcal < 800 || goal.kcal > 8000) throw const ValidationException('kcal target must be 800 – 8,000.');
    if (goal.protein < 0 || goal.protein > 500) throw const ValidationException('Protein target must be 0 – 500 g.');
    return _repo.saveGoal(goal);
  }
}

final class AddActivityUseCase {
  const AddActivityUseCase(this._repo);
  final NutritionRepo _repo;

  Future<void> call(ActivityEntry a) {
    if (a.kcal <= 0) throw const ValidationException('Enter the kcal burned.');
    return _repo.addActivity(a);
  }
}

/// Builds per-day summaries with energy in vs out (F-NU-04 / F-NU-05). Pure.
final class BuildDailySummariesUseCase {
  const BuildDailySummariesUseCase();

  List<DailySummary> call({
    required List<DateTime> days,
    required List<FoodLogEntry> entries,
    NutritionGoal? goal,
    UserProfile? profile,
    List<BodyEntry> body = const [],
    List<Session> sessions = const [],
    List<ActivityEntry> activities = const [],
  }) {
    final weights = body.where((b) => b.weight != null).toList()..sort((a, b) => a.day.compareTo(b.day));
    return [
      for (final day in days)
        DailySummary(
          day: day,
          entries: entries.where((e) => e.day.isSameDay(day)).toList(),
          goal: goal,
          out: profile == null ? null : _out(day, profile, weights, sessions, activities),
        ),
    ];
  }

  EnergyOut _out(
    DateTime day,
    UserProfile p,
    List<BodyEntry> weights,
    List<Session> sessions,
    List<ActivityEntry> acts,
  ) {
    double? w;
    for (final b in weights) {
      if (b.day.isAfter(day)) break;
      w = b.weight;
    }
    final bmr = EnergyCalculator.bmrFor(p, weightKg: w, at: day);
    return EnergyOut(
      bmr: bmr,
      everyday: bmr * (p.activity.factor - 1),
      workouts: sessions.where((s) => s.startedAt.isSameDay(day)).fold(0.0, (a, s) => a + (s.kcalBurned ?? 0)),
      activities: acts.where((a) => a.day.isSameDay(day)).fold(0.0, (a, x) => a + x.kcal),
    );
  }
}
