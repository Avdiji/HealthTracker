import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/services/db/app_database.dart';

import '../fixtures/schema_v1.dart';

void main() {
  test('v1 → v2: plans and rest times are dropped, workouts and sessions are kept', () async {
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

    Future<List<String>> columns(String t) =>
        db.customSelect('PRAGMA table_info("$t")').map((r) => r.read<String>('name')).get();
    expect(await columns('sessions'), isNot(contains('plan_id')));
    expect(await columns('workouts'), isNot(contains('default_rest_sec')));
    expect(await columns('workout_exercises'), isNot(contains('rest_sec')));

    expect(await db.select(db.workouts).get(), hasLength(1));
    expect((await db.select(db.workoutExercises).getSingle()).targetSets, 5);
    expect((await db.select(db.sessions).getSingle()).workoutId, 1);
    expect(await db.select(db.setLogs).get(), hasLength(1));
    expect((await db.select(db.proposals).get()).map((p) => p.kind), ['food']);

    final index = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'index' AND name = 'sessions_started'")
        .get();
    expect(index, hasLength(1));
    final fkErrors = await db.customSelect('PRAGMA foreign_key_check').get();
    expect(fkErrors, isEmpty);
  });
}
