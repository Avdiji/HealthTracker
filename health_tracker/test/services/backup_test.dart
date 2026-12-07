import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/approvals/data/proposal_committer.dart';
import 'package:health_tracker/core/approvals/domain/proposal_entity.dart';
import 'package:health_tracker/core/approvals/domain/proposal_payloads.dart';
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

  test('not a backup → readable error', () {
    expect(() => JsonBackupService.parse('{"tables":{}}'), throwsA(anything));
  });
}
