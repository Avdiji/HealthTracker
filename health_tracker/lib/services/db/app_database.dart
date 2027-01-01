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
    WorkoutPlans,
    PlanChanges,
    OrderSlots,
    SavedFoods,
    FoodLog,
    BodyEntries,
    Proposals,
    ToolCalls,
    KeyValues,
  ],
)
final class AppDatabase extends _$AppDatabase {
  /// Widgets save through a second connection (`widget_sync.dart`), so each one waits for the other instead of failing.
  AppDatabase()
    : super(
        driftDatabase(
          name: 'health_tracker',
          native: DriftNativeOptions(setup: (db) => db.execute('PRAGMA busy_timeout = 5000')),
        ),
      );

  /// In-memory or custom executor, used by tests.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 7;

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
        await m.alterTable(TableMigration(workoutExercises, newColumns: [workoutExercises.targetsChangedAt]));
        await customStatement('DROP TABLE IF EXISTS plan_days');
        await customStatement('DROP TABLE IF EXISTS plans');
        await customStatement('CREATE INDEX IF NOT EXISTS sessions_started ON sessions (started_at)');
        await customStatement("DELETE FROM proposals WHERE kind = 'plan'");
      }
      if (from < 3) await _toSchema3(m);
      if (from < 4) {
        // v4: AI runs inside the app with the user's API key. No hand-offs to the Claude app, any provider can be the source.
        await m.alterTable(TableMigration(proposals));
        await customStatement('DROP TABLE IF EXISTS handoffs');
        for (final t in ['food_log', 'saved_foods', 'exercises', 'workouts', 'sessions', 'body_entries']) {
          await customStatement("UPDATE $t SET source = 'ai' WHERE source = 'claude'");
        }
      }
      if (from < 5) {
        // v5: workouts can be planned.
        await m.createTable(workoutPlans);
        await m.createTable(planChanges);
        await m.createTable(orderSlots);
      }
      // v6: new targets win over the last session in the logger. Rebuilding the table for v2 already added the column.
      if (from >= 2 && from < 6) await m.addColumn(workoutExercises, workoutExercises.targetsChangedAt);
      if (from < 7) {
        // v7: no manual activities; single exercises are logged instead. Proposals about them can't be approved any more.
        await customStatement('DROP TABLE IF EXISTS activities');
        await customStatement("""DELETE FROM proposals WHERE payload_json LIKE '%"type":"activity"%'""");
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// v3: no foods or dishes. Every log entry stands alone; foods and dishes become saved items, so nothing is lost.
  Future<void> _toSchema3(Migrator m) async {
    await m.createTable(savedFoods);
    // A food becomes one portion: its first serving, else 100 g.
    await customStatement('''
      INSERT INTO saved_foods (name, grams, kcal, protein, carbs, fat, barcode, source, favorite, created_at, last_used_at)
      SELECT CASE WHEN brand = '' THEN name ELSE name || ' · ' || brand END, g,
             kcal100 * g / 100, protein100 * g / 100, carbs100 * g / 100, fat100 * g / 100,
             barcode, CASE WHEN source = 'seed' THEN 'manual' ELSE source END, favorite, created_at, last_used_at
      FROM (SELECT *, COALESCE(json_extract(servings_json, '\$[0].grams'), 100) AS g FROM foods)
    ''');
    // A dish becomes one serving; its ingredients are kept as text in the note, in their order.
    final dishes = await customSelect('SELECT * FROM dishes ORDER BY id').get();
    for (final d in dishes) {
      final ings = await customSelect(
        '''
        SELECT f.name, di.grams, f.kcal100, f.protein100, f.carbs100, f.fat100
        FROM dish_ingredients di JOIN foods f ON f.id = di.food_id
        WHERE di.dish_id = ? ORDER BY di.position
        ''',
        variables: [Variable<int>(d.read<int>('id'))],
      ).get();
      final raw = d.read<double>('servings');
      final servings = raw <= 0 ? 1.0 : raw;
      double sum(String col) => ings.fold(0.0, (a, i) => a + i.read<double>(col) * i.read<double>('grams') / 100);
      final grams = ings.fold(0.0, (a, i) => a + i.read<double>('grams'));
      final note = [
        d.read<String>('notes'),
        ings.map((i) => '${i.read<String>('name')} ${i.read<double>('grams').round()} g').join(', '),
      ].where((x) => x.trim().isNotEmpty).join('\n');
      await customStatement(
        '''
        INSERT INTO saved_foods (name, grams, kcal, protein, carbs, fat, note, source, favorite, created_at, last_used_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ''',
        [
          d.read<String>('name'),
          grams <= 0 ? null : grams / servings,
          sum('kcal100') / servings,
          sum('protein100') / servings,
          sum('carbs100') / servings,
          sum('fat100') / servings,
          note,
          d.read<String>('source'),
          d.data['favorite'],
          d.data['created_at'],
          d.data['last_used_at'],
        ],
      );
    }
    // Rebuilding drops food_log.food_id / dish_id; entries already carry their own values.
    await m.alterTable(TableMigration(foodLog));
    await customStatement('DROP TABLE IF EXISTS dish_ingredients');
    await customStatement('DROP TABLE IF EXISTS dishes');
    await customStatement('DROP TABLE IF EXISTS foods');
    await customStatement('CREATE INDEX IF NOT EXISTS food_log_day ON food_log (day)');
    await customStatement("DELETE FROM proposals WHERE kind IN ('food', 'dish')");
  }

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
    workoutPlans,
    planChanges,
    orderSlots,
    savedFoods,
    foodLog,
    bodyEntries,
    proposals,
    toolCalls,
    keyValues,
  ];
}

/// Opened in `main.dart` and injected through a provider override.
final appDatabaseProvider = Provider<AppDatabase>((ref) => throw UnimplementedError('override in main'));
