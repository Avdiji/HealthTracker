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

  /// manual | seed | claude | import
  TextColumn get source => text().withDefault(const Constant('manual'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('WorkoutRow')
class Workouts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  IntColumn get defaultRestSec => integer().withDefault(const Constant(120))();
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
  IntColumn get restSec => integer().nullable()();
}

@DataClassName('PlanRow')
class Plans extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get goal => text().withDefault(const Constant(''))();
  DateTimeColumn get startDate => dateTime()();
  IntColumn get weeks => integer().withDefault(const Constant(8))();
  BoolColumn get isActive => boolean().withDefault(const Constant(false))();
  TextColumn get source => text().withDefault(const Constant('manual'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('PlanDayRow')
class PlanDays extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get planId => integer().references(Plans, #id, onDelete: KeyAction.cascade)();

  /// 1 = Monday … 7 = Sunday.
  IntColumn get weekday => integer()();
  IntColumn get workoutId => integer().references(Workouts, #id, onDelete: KeyAction.cascade)();

  /// Planned time as minutes after midnight, optional.
  IntColumn get timeOfDay => integer().nullable()();
}

@DataClassName('SessionRow')
class Sessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get workoutId => integer().nullable().references(Workouts, #id, onDelete: KeyAction.setNull)();
  IntColumn get planId => integer().nullable().references(Plans, #id, onDelete: KeyAction.setNull)();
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
