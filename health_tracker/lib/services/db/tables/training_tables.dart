import 'package:drift/drift.dart';

@DataClassName('ExerciseRow')
class Exercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();

  /// Comma-separated muscle groups.
  TextColumn get muscleGroups => text().withDefault(const Constant(''))();
  TextColumn get equipment => text().withDefault(const Constant(''))();

  /// legs | push | pull | core | cardio | other
  TextColumn get category => text().withDefault(const Constant('other'))();

  /// repsWeight | reps | time | distance
  TextColumn get trackingType => text().withDefault(const Constant('repsWeight'))();
  TextColumn get unit => text().withDefault(const Constant('kg'))();
  TextColumn get notes => text().withDefault(const Constant(''))();

  /// manual | seed | ai | import
  TextColumn get source => text().withDefault(const Constant('manual'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('WorkoutRow')
class Workouts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get source => text().withDefault(const Constant('manual'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('WorkoutExerciseRow')
class WorkoutExercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get workoutId => integer().references(Workouts, #id, onDelete: KeyAction.cascade)();
  IntColumn get exerciseId => integer().references(Exercises, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  IntColumn get targetSets => integer().withDefault(const Constant(3))();
  IntColumn get targetReps => integer().nullable()();
  RealColumn get targetWeight => real().nullable()();
  IntColumn get targetDurationSec => integer().nullable()();
  RealColumn get targetDistance => real().nullable()();

  /// When reps, weight, duration or distance were last changed; null = never.
  DateTimeColumn get targetsChangedAt => dateTime().nullable()();
}

@DataClassName('SessionRow')
class Sessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get workoutId => integer().nullable().references(Workouts, #id, onDelete: KeyAction.setNull)();
  DateTimeColumn get startedAt => dateTime()();

  /// Null while the session is running.
  DateTimeColumn get endedAt => dateTime().nullable()();
  RealColumn get kcalBurned => real().nullable()();
  BoolColumn get kcalManual => boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get source => text().withDefault(const Constant('manual'))();
}

@DataClassName('SetLogRow')
class SetLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId => integer().references(Sessions, #id, onDelete: KeyAction.cascade)();
  IntColumn get exerciseId => integer().references(Exercises, #id, onDelete: KeyAction.cascade)();

  /// Order of the exercise inside the session.
  IntColumn get exerciseOrder => integer()();
  IntColumn get setIndex => integer()();
  RealColumn get weight => real().nullable()();
  IntColumn get reps => integer().nullable()();
  IntColumn get durationSec => integer().nullable()();
  RealColumn get distance => real().nullable()();
  BoolColumn get isPr => boolean().withDefault(const Constant(false))();
  DateTimeColumn get loggedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Weekday and interval plans (F-WO-10), at most one per workout. The order has its own table.
@DataClassName('WorkoutPlanRow')
class WorkoutPlans extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get workoutId => integer().unique().references(Workouts, #id, onDelete: KeyAction.cascade)();

  /// weekdays | interval
  TextColumn get type => text()();

  /// Comma-separated, 1 = Monday.
  TextColumn get weekdays => text().withDefault(const Constant(''))();
  IntColumn get everyDays => integer().withDefault(const Constant(1))();

  /// yyyy-MM-dd
  TextColumn get startDay => text()();
}

/// Single workouts of a weekday or interval plan that were skipped or moved (F-WO-12).
@DataClassName('PlanChangeRow')
class PlanChanges extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get workoutId => integer().references(Workouts, #id, onDelete: KeyAction.cascade)();

  /// The day the plan had for it, yyyy-MM-dd.
  TextColumn get day => text()();

  /// Null = skipped.
  TextColumn get movedTo => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {workoutId, day},
  ];
}

/// The repeating order of workouts and rest days (F-WO-11).
@DataClassName('OrderSlotRow')
class OrderSlots extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get position => integer()();

  /// Null = rest day.
  IntColumn get workoutId => integer().nullable().references(Workouts, #id, onDelete: KeyAction.cascade)();

  /// Only set on the entry that comes next, yyyy-MM-dd.
  TextColumn get dueDay => text().nullable()();
}
