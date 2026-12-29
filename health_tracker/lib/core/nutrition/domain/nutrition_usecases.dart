import '../../../utils/exceptions/app_exception.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../body/domain/body_entry_entity.dart';
import '../../saved_foods/domain/saved_food_entity.dart';
import '../../saved_foods/domain/saved_food_repo.dart';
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

/// Logs one thing eaten as its own entry (F-NU-01 / F-NU-06). With [save] a copy also goes to the saved list,
/// which only the user decides; with [savedId] the saved item it came from is marked as used.
final class AddEntryUseCase {
  const AddEntryUseCase(this._repo, this._saved);
  final NutritionRepo _repo;
  final SavedFoodRepo _saved;

  Future<int> call({
    required String name,
    double? grams,
    required Macros macros,
    String note = '',
    required Meal meal,
    required DateTime day,
    LogSource source = LogSource.manual,
    bool save = false,
    String? barcode,
    int? savedId,
  }) async {
    final n = name.trim();
    if (n.isEmpty) {
      throw const ValidationException('Give it a name.', code: ErrorCode.nameMissing);
    }
    if (macros.isNegative) {
      throw const ValidationException('Values can not be negative.', code: ErrorCode.negativeValues);
    }
    if (grams != null && grams <= 0) {
      throw const ValidationException('Enter an amount above 0 g.', code: ErrorCode.gramsNotPositive);
    }
    final id = await _repo.add(
      FoodLogEntry(
        day: day.dateOnly,
        loggedAt: logTimeFor(day, meal),
        meal: meal,
        name: n,
        grams: grams,
        macros: macros,
        source: source,
        note: note.trim(),
      ),
    );
    if (save) {
      await _saved.save(
        SavedFood(
          name: n,
          grams: grams,
          macros: macros,
          note: note.trim(),
          barcode: barcode,
          source: source == LogSource.scan ? SavedFoodSource.off : SavedFoodSource.manual,
        ),
      );
    }
    if (savedId != null) await _saved.markUsed(savedId);
    return id;
  }
}

/// Keeps a copy of a logged entry for later. The entry itself stays independent.
final class SaveEntryForLaterUseCase {
  const SaveEntryForLaterUseCase(this._saved);
  final SavedFoodRepo _saved;

  Future<int> call(FoodLogEntry e) => _saved.save(
    SavedFood(
      name: e.name,
      grams: e.grams,
      macros: e.macros,
      note: e.note,
      source: switch (e.source) {
        LogSource.ai || LogSource.claude => SavedFoodSource.ai,
        LogSource.import => SavedFoodSource.import,
        LogSource.scan => SavedFoodSource.off,
        _ => SavedFoodSource.manual,
      },
    ),
  );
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
    if (goal.kcal < 800 || goal.kcal > 8000) {
      throw const ValidationException('kcal target must be 800 – 8000.', code: ErrorCode.kcalTargetRange);
    }
    if (goal.protein < 0 || goal.protein > 500) {
      throw const ValidationException('Protein target must be 0 – 500 g.', code: ErrorCode.proteinTargetRange);
    }
    return _repo.saveGoal(goal);
  }
}

final class AddActivityUseCase {
  const AddActivityUseCase(this._repo);
  final NutritionRepo _repo;

  Future<void> call(ActivityEntry a) {
    if (a.kcal <= 0) {
      throw const ValidationException('Enter the kcal burned.', code: ErrorCode.burnedMissing);
    }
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
