import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/db/app_database.dart';
import '../../../services/db/kv_store.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../../utils/extensions/object_ext.dart';
import '../domain/food_log_entry_entity.dart';
import '../domain/nutrition_goal_entity.dart';
import '../domain/nutrition_repo.dart';

final class NutritionRepoImpl implements NutritionRepo {
  const NutritionRepoImpl(this._db, this._kv);
  final AppDatabase _db;
  final KvStore _kv;

  static FoodLogEntry toEntity(FoodLogRow r) => FoodLogEntry(
    id: r.id,
    day: Days.parse(r.day),
    loggedAt: r.loggedAt,
    meal: Meal.values.asNameMap()[r.meal] ?? Meal.snack,
    name: r.name,
    grams: r.grams,
    servings: r.servings,
    macros: Macros(kcal: r.kcal, protein: r.protein, carbs: r.carbs, fat: r.fat),
    source: LogSource.values.asNameMap()[r.source] ?? LogSource.manual,
    note: r.note,
    groupTitle: r.groupTitle,
  );

  static FoodLogCompanion toCompanion(FoodLogEntry e) => FoodLogCompanion(
    day: Value(e.day.dayKey),
    loggedAt: Value(e.loggedAt),
    meal: Value(e.meal.name),
    name: Value(e.name),
    grams: Value(e.grams),
    servings: Value(e.servings),
    kcal: Value(e.macros.kcal),
    protein: Value(e.macros.protein),
    carbs: Value(e.macros.carbs),
    fat: Value(e.macros.fat),
    source: Value(e.source.name),
    note: Value(e.note),
    groupTitle: Value(e.groupTitle),
  );

  SimpleSelectStatement<$FoodLogTable, FoodLogRow> _range(DateTime from, DateTime to) => _db.select(_db.foodLog)
    ..where((t) => t.day.isBetweenValues(from.dayKey, to.dayKey))
    ..orderBy([(t) => OrderingTerm.asc(t.loggedAt)]);

  @override
  Stream<List<FoodLogEntry>> watchRange(DateTime from, DateTime to) =>
      _range(from, to).watch().map((r) => r.map(toEntity).toList());

  @override
  Future<List<FoodLogEntry>> getRange(DateTime from, DateTime to) async =>
      (await _range(from, to).get()).map(toEntity).toList();

  @override
  Future<FoodLogEntry?> byId(int id) async =>
      (await (_db.select(_db.foodLog)..where((t) => t.id.equals(id))).getSingleOrNull())?.let(toEntity);

  @override
  Future<int> add(FoodLogEntry e) => _db.into(_db.foodLog).insert(toCompanion(e));

  @override
  Future<void> addAll(List<FoodLogEntry> entries) =>
      _db.batch((b) => b.insertAll(_db.foodLog, entries.map(toCompanion)));

  @override
  Future<void> update(FoodLogEntry e) =>
      (_db.update(_db.foodLog)..where((t) => t.id.equals(e.id!))).write(toCompanion(e));

  @override
  Future<void> delete(int id) => (_db.delete(_db.foodLog)..where((t) => t.id.equals(id))).go();

  @override
  Stream<NutritionGoal?> watchGoal() =>
      _kv.watch(KvKeys.targets).map((j) => j == null ? null : NutritionGoal.fromJson(j));

  @override
  Future<NutritionGoal?> getGoal() async {
    final j = await _kv.read(KvKeys.targets);
    return j == null ? null : NutritionGoal.fromJson(j);
  }

  @override
  Future<void> saveGoal(NutritionGoal goal) async {
    final old = await getGoal();
    final changedAt = old != null && old.sameValues(goal) ? old.changedAt : DateTime.now();
    await _kv.write(
      KvKeys.targets,
      NutritionGoal(kcal: goal.kcal, protein: goal.protein, carbs: goal.carbs, changedAt: changedAt).toJson(),
    );
  }

  static ActivityEntry _act(ActivityRow r) =>
      ActivityEntry(id: r.id, day: Days.parse(r.day), name: r.name, kcal: r.kcal);

  @override
  Stream<List<ActivityEntry>> watchActivities(DateTime from, DateTime to) => (_db.select(
    _db.activities,
  )..where((t) => t.day.isBetweenValues(from.dayKey, to.dayKey))).watch().map((r) => r.map(_act).toList());

  @override
  Future<List<ActivityEntry>> getActivities(DateTime from, DateTime to) async => (await (_db.select(
    _db.activities,
  )..where((t) => t.day.isBetweenValues(from.dayKey, to.dayKey))).get()).map(_act).toList();

  @override
  Future<ActivityEntry?> activityById(int id) async =>
      (await (_db.select(_db.activities)..where((t) => t.id.equals(id))).getSingleOrNull())?.let(_act);

  @override
  Future<void> updateActivity(ActivityEntry a) => (_db.update(_db.activities)..where((t) => t.id.equals(a.id!))).write(
    ActivitiesCompanion(day: Value(a.day.dayKey), name: Value(a.name), kcal: Value(a.kcal)),
  );

  @override
  Future<void> addActivity(ActivityEntry a) =>
      _db.into(_db.activities).insert(ActivitiesCompanion.insert(day: a.day.dayKey, name: a.name, kcal: a.kcal));

  @override
  Future<void> deleteActivity(int id) => (_db.delete(_db.activities)..where((t) => t.id.equals(id))).go();
}

final nutritionRepoProvider = Provider<NutritionRepo>(
  (ref) => NutritionRepoImpl(ref.watch(appDatabaseProvider), ref.watch(kvStoreProvider)),
);
