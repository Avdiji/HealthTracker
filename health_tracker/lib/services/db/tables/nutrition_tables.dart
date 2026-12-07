import 'package:drift/drift.dart';

@DataClassName('FoodRow')
class Foods extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get brand => text().withDefault(const Constant(''))();
  RealColumn get kcal100 => real()();
  RealColumn get protein100 => real().withDefault(const Constant(0))();
  RealColumn get carbs100 => real().withDefault(const Constant(0))();
  RealColumn get fat100 => real().withDefault(const Constant(0))();

  /// JSON list of {"label": String, "grams": num}.
  TextColumn get servingsJson => text().withDefault(const Constant('[]'))();
  TextColumn get barcode => text().nullable()();

  /// manual | off | claude | import
  TextColumn get source => text().withDefault(const Constant('manual'))();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get lastUsedAt => dateTime().nullable()();
}

@DataClassName('DishRow')
class Dishes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  RealColumn get servings => real().withDefault(const Constant(1))();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get source => text().withDefault(const Constant('manual'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get lastUsedAt => dateTime().nullable()();
}

@DataClassName('DishIngredientRow')
class DishIngredients extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get dishId => integer().references(Dishes, #id, onDelete: KeyAction.cascade)();
  IntColumn get foodId => integer().references(Foods, #id, onDelete: KeyAction.cascade)();
  RealColumn get grams => real()();
  IntColumn get position => integer()();
}

@DataClassName('FoodLogRow')
class FoodLog extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Local calendar day, `yyyy-MM-dd`.
  TextColumn get day => text()();
  DateTimeColumn get loggedAt => dateTime()();

  /// breakfast | lunch | dinner | snack
  TextColumn get meal => text()();
  TextColumn get name => text()();
  IntColumn get foodId => integer().nullable().references(Foods, #id, onDelete: KeyAction.setNull)();
  IntColumn get dishId => integer().nullable().references(Dishes, #id, onDelete: KeyAction.setNull)();
  RealColumn get grams => real().nullable()();
  RealColumn get servings => real().nullable()();
  RealColumn get kcal => real()();
  RealColumn get protein => real().withDefault(const Constant(0))();
  RealColumn get carbs => real().withDefault(const Constant(0))();
  RealColumn get fat => real().withDefault(const Constant(0))();

  /// food | dish | quick | scan | claude | import
  TextColumn get source => text().withDefault(const Constant('food'))();
  TextColumn get note => text().withDefault(const Constant(''))();

  /// Optional group title, e.g. "Chicken rice bowl" for a meal proposal with several items.
  TextColumn get groupTitle => text().nullable()();
}

/// Manual activity entries (F-NU-04), e.g. "Walk 45 min · 180 kcal".
@DataClassName('ActivityRow')
class Activities extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get day => text()();
  TextColumn get name => text()();
  RealColumn get kcal => real()();
}
