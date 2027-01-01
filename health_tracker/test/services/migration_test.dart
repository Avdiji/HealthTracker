import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/services/db/app_database.dart';

import '../fixtures/schema_v1.dart';

void main() {
  test(
    'v1 → v6: old plans, rest times, foods and dishes are dropped; workouts, sessions and log entries are kept',
    () async {
      final db = AppDatabase.forTesting(
        NativeDatabase.memory(
          setup: (raw) {
            for (final s in schemaV1) {
              raw.execute(s);
            }
            raw.execute('''
            INSERT INTO exercises (id, name) VALUES (1, 'Squat');
            INSERT INTO workouts (id, name, default_rest_sec) VALUES (1, 'Lower A', 180);
            INSERT INTO workout_exercises (workout_id, exercise_id, position, target_sets, target_reps, rest_sec)
              VALUES (1, 1, 0, 5, 5, 240);
            INSERT INTO plans (id, name, start_date) VALUES (1, 'Strength', 0);
            INSERT INTO plan_days (plan_id, weekday, workout_id) VALUES (1, 1, 1);
            INSERT INTO sessions (id, name, workout_id, plan_id, started_at, ended_at) VALUES (1, 'Lower A', 1, 1, 0, 60);
            INSERT INTO set_logs (session_id, exercise_id, exercise_order, set_index, weight, reps)
              VALUES (1, 1, 0, 0, 100, 5);
            INSERT INTO proposals (kind, payload_json, title, origin) VALUES ('plan', '{}', 'P', 'claude');
            INSERT INTO proposals (kind, payload_json, title, origin) VALUES ('food', '{}', 'F', 'claude');
            INSERT INTO proposals (kind, payload_json, title, origin) VALUES ('workout', '{}', 'W', 'claude');
            INSERT INTO foods (id, name, kcal100, protein100, carbs100, fat100) VALUES (1, 'Rice', 130, 2.7, 28, 0.3);
            INSERT INTO foods (id, name, brand, kcal100, protein100, servings_json, barcode, source, favorite)
              VALUES (2, 'Oats', 'Kölln', 370, 13, '[{"label":"1 cup","grams":40}]', '4000', 'off', 1);
            INSERT INTO dishes (id, name, servings, notes) VALUES (1, 'Chili', 2, 'Family recipe');
            INSERT INTO dish_ingredients (dish_id, food_id, grams, position) VALUES (1, 1, 200, 0);
            INSERT INTO dish_ingredients (dish_id, food_id, grams, position) VALUES (1, 2, 100, 1);
            INSERT INTO food_log (day, logged_at, meal, name, food_id, grams, kcal, source)
              VALUES ('2026-11-02', 0, 'lunch', 'Rice', 1, 200, 260, 'claude');
            INSERT INTO handoffs (id, kind, instruction) VALUES ('H-1', 'import', 'x');
          ''');
            raw.execute('PRAGMA user_version = 1');
          },
        ),
      );
      addTearDown(db.close);

      final tables = await db
          .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
          .map((r) => r.read<String>('name'))
          .get();
      expect(tables, isNot(contains('plans')));
      expect(tables, isNot(contains('plan_days')));
      expect(tables, isNot(contains('activities')));
      expect(tables, isNot(anyOf(contains('foods'), contains('dishes'), contains('dish_ingredients'))));

      Future<List<String>> columns(String t) =>
          db.customSelect('PRAGMA table_info("$t")').map((r) => r.read<String>('name')).get();
      expect(await columns('sessions'), isNot(contains('plan_id')));
      expect(await columns('workouts'), isNot(contains('default_rest_sec')));
      expect(await columns('workout_exercises'), allOf(isNot(contains('rest_sec')), contains('targets_changed_at')));

      expect(await db.select(db.workouts).get(), hasLength(1));
      expect((await db.select(db.workoutExercises).getSingle()).targetSets, 5);
      expect((await db.select(db.sessions).getSingle()).workoutId, 1);
      expect(await db.select(db.setLogs).get(), hasLength(1));
      expect((await db.select(db.proposals).get()).map((p) => p.kind), ['workout']);

      expect(await columns('food_log'), isNot(anyOf(contains('food_id'), contains('dish_id'))));
      final log = await db.select(db.foodLog).getSingle();
      expect((log.name, log.grams, log.kcal), ('Rice', 200, 260));
      expect(log.source, 'ai', reason: 'entries from Claude now belong to "AI"');
      expect(tables, isNot(contains('handoffs')));
      expect(await columns('proposals'), isNot(contains('handoff_id')));

      final saved = {for (final s in await db.select(db.savedFoods).get()) s.name: s};
      expect(saved.keys, unorderedEquals(['Rice', 'Oats · Kölln', 'Chili']));
      expect((saved['Rice']!.grams, saved['Rice']!.kcal), (100, 130));
      final oats = saved['Oats · Kölln']!;
      expect((oats.grams, oats.kcal, oats.barcode, oats.source, oats.favorite), (40, 148, '4000', 'off', true));
      final chili = saved['Chili']!;
      expect(chili.grams, 150);
      expect(chili.kcal, closeTo(315, 1e-9));
      expect(chili.note, 'Family recipe\nRice 200 g, Oats 100 g');

      expect(tables, containsAll(['workout_plans', 'plan_changes', 'order_slots']));
      expect(await db.select(db.workoutPlans).get(), isEmpty);

      final index = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' AND name IN ('sessions_started', 'food_log_day')",
          )
          .get();
      expect(index, hasLength(2));
      final fkErrors = await db.customSelect('PRAGMA foreign_key_check').get();
      expect(fkErrors, isEmpty);
    },
  );

  test('v5 → v6: workouts keep their targets, none of them counts as changed', () async {
    final dir = await Directory.systemTemp.createTemp('health_tracker_test');
    final file = File('${dir.path}/v5.sqlite');
    final old = AppDatabase.forTesting(NativeDatabase(file));
    // Schema 5 is the current one without the new column.
    await old.customStatement('ALTER TABLE workout_exercises DROP COLUMN targets_changed_at');
    await old.customStatement("INSERT INTO exercises (id, name) VALUES (1, 'Squat')");
    await old.customStatement("INSERT INTO workouts (id, name) VALUES (1, 'Lower A')");
    await old.customStatement(
      'INSERT INTO workout_exercises (workout_id, exercise_id, position, target_reps, target_weight) VALUES (1, 1, 0, 5, 100)',
    );
    await old.customStatement('PRAGMA user_version = 5');
    await old.close();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(() async {
      await db.close();
      await dir.delete(recursive: true);
    });
    final row = await db.select(db.workoutExercises).getSingle();
    expect((row.targetReps, row.targetWeight, row.targetsChangedAt), (5, 100, null));
  });

  test('v6 → v7: activities go, with the proposals about them; everything else stays', () async {
    final dir = await Directory.systemTemp.createTemp('health_tracker_test');
    final file = File('${dir.path}/v6.sqlite');
    final old = AppDatabase.forTesting(NativeDatabase(file));
    await old.customStatement(
      'CREATE TABLE activities (id INTEGER PRIMARY KEY AUTOINCREMENT, day TEXT NOT NULL, name TEXT NOT NULL, kcal REAL NOT NULL)',
    );
    await old.customStatement("INSERT INTO activities (day, name, kcal) VALUES ('2026-12-01', 'Walk', 180)");
    await old.customStatement("INSERT INTO sessions (name, started_at) VALUES ('Push', 0)");
    for (final type in ['activity', 'session']) {
      await old.customStatement('INSERT INTO proposals (kind, payload_json, title, origin) VALUES (?, ?, ?, ?)', [
        'delete',
        jsonEncode({
          'items': [
            {'include': true, 'type': type, 'id': 1},
          ],
        }),
        type,
        'propose_delete',
      ]);
    }
    await old.customStatement('PRAGMA user_version = 6');
    await old.close();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(() async {
      await db.close();
      await dir.delete(recursive: true);
    });
    expect((await db.select(db.sessions).getSingle()).name, 'Push');
    expect((await db.select(db.proposals).get()).map((p) => p.title), ['session']);
    final left = await db.customSelect("SELECT 1 FROM sqlite_master WHERE name = 'activities'").get();
    expect(left, isEmpty);
  });
}
