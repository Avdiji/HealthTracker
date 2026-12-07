import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tables/misc_tables.dart';
import 'tables/nutrition_tables.dart';
import 'tables/training_tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Exercises,
    Workouts,
    WorkoutExercises,
    Sessions,
    SetLogs,
    Foods,
    Dishes,
    DishIngredients,
    FoodLog,
    Activities,
    BodyEntries,
    Proposals,
    Handoffs,
    ToolCalls,
    KeyValues,
  ],
)
final class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'health_tracker'));

  /// In-memory or custom executor, used by tests.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement('CREATE INDEX food_log_day ON food_log (day)');
      await customStatement('CREATE INDEX set_logs_exercise ON set_logs (exercise_id)');
      await customStatement('CREATE INDEX sessions_started ON sessions (started_at)');
    },
    onUpgrade: (m, from, to) async {
      // Foreign keys are still off here (they are switched on in beforeOpen), so tables can be rebuilt.
      if (from < 2) {
        // v2: no plans, no rest times. Rebuilding drops the removed columns, including sessions.plan_id.
        await m.alterTable(TableMigration(sessions));
        await m.alterTable(TableMigration(workouts));
        await m.alterTable(TableMigration(workoutExercises));
        await customStatement('DROP TABLE IF EXISTS plan_days');
        await customStatement('DROP TABLE IF EXISTS plans');
        await customStatement('CREATE INDEX IF NOT EXISTS sessions_started ON sessions (started_at)');
        await customStatement("DELETE FROM proposals WHERE kind = 'plan'");
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Emits [load] now and again after every write to one of [tables].
  /// Used by repos whose entities span several tables (aggregates).
  Stream<T> watchOn<T>(List<ResultSetImplementation<dynamic, dynamic>> tables, Future<T> Function() load) async* {
    yield await load();
    await for (final _ in tableUpdates(TableUpdateQuery.onAllTables(tables))) {
      yield await load();
    }
  }

  /// Ordered list of all tables, parents before children (used by backup).
  List<TableInfo<Table, Object?>> get backupTables => [
    exercises,
    workouts,
    workoutExercises,
    sessions,
    setLogs,
    foods,
    dishes,
    dishIngredients,
    foodLog,
    activities,
    bodyEntries,
    proposals,
    handoffs,
    toolCalls,
    keyValues,
  ];
}

/// Opened in `main.dart` and injected through a provider override.
final appDatabaseProvider = Provider<AppDatabase>((ref) => throw UnimplementedError('override in main'));
