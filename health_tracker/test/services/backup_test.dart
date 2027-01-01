import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/approvals/data/proposal_committer.dart';
import 'package:health_tracker/core/approvals/domain/proposal_entity.dart';
import 'package:health_tracker/core/approvals/domain/proposal_payloads.dart';
import 'package:health_tracker/core/sessions/data/session_repo_impl.dart';
import 'package:health_tracker/services/backup/json_backup_service.dart';

import '../helpers/test_container.dart';

void main() {
  final log = ProposalPayloads.normalize(ProposalKind.sessionLog, {
    'sessions': [
      {
        'name': 'Lower A',
        'started_at': '2026-11-02T18:00:00',
        'exercises': [
          {
            'name': 'Back Squat',
            'sets': [
              {'weight_kg': 100, 'reps': 5},
              {'weight_kg': 105, 'reps': 5},
            ],
          },
        ],
      },
    ],
  });

  test('export → replace into an empty DB restores all rows; merge adds no duplicates', () async {
    final (a, dbA) = testContainer();
    final (b, dbB) = testContainer();
    addTearDown(() async {
      await disposeAll(a, dbA);
      await disposeAll(b, dbB);
    });
    await a.read(proposalCommitterProvider).commit(ProposalKind.sessionLog, log, source: 'import');
    final json = jsonEncode(await a.read(jsonBackupServiceProvider).export());

    final tables = JsonBackupService.parse(json);
    await b.read(jsonBackupServiceProvider).import(tables, ImportMode.replace);
    expect(await dbB.select(dbB.setLogs).get(), hasLength(2));
    expect(await dbB.select(dbB.sessions).get(), hasLength(1));

    await b.read(jsonBackupServiceProvider).import(tables, ImportMode.merge);
    expect(await dbB.select(dbB.sessions).get(), hasLength(1), reason: 'same session is matched, not duplicated');
    expect(await dbB.select(dbB.setLogs).get(), hasLength(2));
    expect(await dbB.select(dbB.exercises).get(), hasLength(1));
  });

  for (final mode in ImportMode.values) {
    test('open screens show imported workouts right away (${mode.name})', () async {
      final (a, dbA) = testContainer();
      final (b, dbB) = testContainer();
      addTearDown(() async {
        await disposeAll(a, dbA);
        await disposeAll(b, dbB);
      });
      await a.read(proposalCommitterProvider).commit(ProposalKind.sessionLog, log, source: 'import');
      final tables = JsonBackupService.parse(jsonEncode(await a.read(jsonBackupServiceProvider).export()));

      final seen = <int>[];
      b
          .read(sessionRepoProvider)
          .watchRange(DateTime(2026), DateTime(2027))
          .listen((l) => seen.add(l.fold(0, (n, s) => n + s.sets.length)));
      await pumpEventQueue();
      expect(seen, [0]);
      await b.read(jsonBackupServiceProvider).import(tables, mode);
      await pumpEventQueue();
      expect(seen.last, 2, reason: 'the history has the workout with its two sets');
    });
  }

  test('a backup from before v2 (plans, rest times) still imports; the removed parts are skipped', () async {
    final (c, db) = testContainer();
    addTearDown(() => disposeAll(c, db));
    final tables = JsonBackupService.parse(
      jsonEncode({
        'format': JsonBackupService.format,
        'schema_version': 1,
        'tables': {
          'exercises': [
            {'id': 7, 'name': 'Squat'},
          ],
          'workouts': [
            {'id': 3, 'name': 'Lower A', 'default_rest_sec': 180},
          ],
          'workout_exercises': [
            {'id': 1, 'workout_id': 3, 'exercise_id': 7, 'position': 0, 'target_sets': 5, 'rest_sec': 240},
          ],
          'plans': [
            {'id': 1, 'name': 'Strength', 'start_date': 0},
          ],
          'plan_days': [
            {'id': 1, 'plan_id': 1, 'weekday': 1, 'workout_id': 3},
          ],
          'sessions': [
            {
              'id': 5,
              'name': 'Lower A',
              'workout_id': 3,
              'plan_id': 1,
              'started_at': 1700000000,
              'ended_at': 1700003600,
            },
          ],
          'proposals': [
            {'id': 1, 'kind': 'plan', 'payload_json': '{}', 'title': 'P', 'origin': 'claude'},
          ],
        },
      }),
    );
    await c.read(jsonBackupServiceProvider).import(tables, ImportMode.replace);
    expect((await db.select(db.workoutExercises).getSingle()).targetSets, 5);
    expect((await db.select(db.sessions).getSingle()).workoutId, 3);
    expect(await db.select(db.proposals).get(), isEmpty);
  });

  test('a backup from before v3 (foods, dishes) imports them as saved items; log entries stand alone', () async {
    final (c, db) = testContainer();
    addTearDown(() => disposeAll(c, db));
    final tables = JsonBackupService.parse(
      jsonEncode({
        'format': JsonBackupService.format,
        'schema_version': 1,
        'tables': {
          'foods': [
            {'id': 4, 'name': 'Rice', 'brand': '', 'kcal100': 130, 'protein100': 2.7, 'servings_json': '[]'},
          ],
          'dishes': [
            {'id': 2, 'name': 'Rice bowl', 'servings': 2, 'notes': ''},
          ],
          'dish_ingredients': [
            {'id': 1, 'dish_id': 2, 'food_id': 4, 'grams': 300, 'position': 0},
          ],
          'food_log': [
            {
              'id': 1,
              'day': '2026-11-02',
              'logged_at': 1700000000,
              'meal': 'lunch',
              'name': 'Rice',
              'food_id': 4,
              'grams': 200,
              'kcal': 260,
            },
          ],
          'proposals': [
            {'id': 1, 'kind': 'dish', 'payload_json': '{}', 'title': 'D', 'origin': 'claude'},
          ],
        },
      }),
    );
    await c.read(jsonBackupServiceProvider).import(tables, ImportMode.replace);
    final saved = {for (final s in await db.select(db.savedFoods).get()) s.name: s};
    expect((saved['Rice']!.grams, saved['Rice']!.kcal), (100, 130));
    expect((saved['Rice bowl']!.grams, saved['Rice bowl']!.kcal, saved['Rice bowl']!.note), (150, 195, 'Rice 300 g'));
    expect((await db.select(db.foodLog).getSingle()).kcal, 260);
    expect(await db.select(db.proposals).get(), isEmpty);
  });

  test('not a backup → readable error', () {
    expect(() => JsonBackupService.parse('{"tables":{}}'), throwsA(anything));
  });
}
