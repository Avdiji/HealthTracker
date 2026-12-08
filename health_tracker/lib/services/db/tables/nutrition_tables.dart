import 'package:drift/drift.dart';

/// Items the user chose to keep for later (schema 3). Logging one copies its values into a new log entry.
@DataClassName('SavedFoodRow')
class SavedFoods extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();

  /// Portion the macros are for; null when unknown.
  RealColumn get grams => real().nullable()();
  RealColumn get kcal => real()();
  RealColumn get protein => real().withDefault(const Constant(0))();
  RealColumn get carbs => real().withDefault(const Constant(0))();
  RealColumn get fat => real().withDefault(const Constant(0))();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get barcode => text().nullable()();

  /// manual | off | claude | import
  TextColumn get source => text().withDefault(const Constant('manual'))();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get lastUsedAt => dateTime().nullable()();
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
  RealColumn get grams => real().nullable()();

  /// Only set on entries logged from a dish before schema 3.
  RealColumn get servings => real().nullable()();
  RealColumn get kcal => real()();
  RealColumn get protein => real().withDefault(const Constant(0))();
  RealColumn get carbs => real().withDefault(const Constant(0))();
  RealColumn get fat => real().withDefault(const Constant(0))();

  /// manual | saved | scan | claude | import (food | dish | quick: before schema 3)
  TextColumn get source => text().withDefault(const Constant('food'))();
  TextColumn get note => text().withDefault(const Constant(''))();

  /// Group title of entries logged together before schema 3; new entries leave it null.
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
