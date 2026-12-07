import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/approvals/domain/proposal_entity.dart';
import 'package:health_tracker/core/approvals/state/pending_proposals_provider.dart';

import '../helpers/test_container.dart';

void main() {
  const meal = {
    'meal': 'dinner',
    'title': 'Chili',
    'items': [
      {'name': 'Chili con carne', 'grams': 400, 'kcal_per_100g': 120, 'protein_per_100g': 9},
      {'name': 'Rice', 'grams': 150, 'kcal_per_100g': 130},
    ],
  };

  test('nothing is saved before approval; approve writes, reject does not', () async {
    final (c, db) = testContainer();
    addTearDown(() => disposeAll(c, db));

    final p = await c.read(createProposalProvider)(
      kind: ProposalKind.mealLog,
      payload: meal,
      origin: 'propose_meal_log',
    );
    expect(await db.select(db.foodLog).get(), isEmpty, reason: 'proposal alone must not write');

    final rejected = await c.read(createProposalProvider)(
      kind: ProposalKind.mealLog,
      payload: meal,
      origin: 'propose_meal_log',
    );
    await c.read(rejectProposalProvider)(rejected.id!);
    expect(await db.select(db.foodLog).get(), isEmpty);

    // The user unchecks the rice before approving.
    final edited = Map<String, dynamic>.of(p.payload);
    edited['items'] = [
      (p.payload['items'] as List)[0],
      {...((p.payload['items'] as List)[1] as Map).cast<String, dynamic>(), 'include': false},
    ];
    await c.read(approveProposalProvider)(p.id!, editedPayload: edited);
    final rows = await db.select(db.foodLog).get();
    expect(rows, hasLength(1));
    expect(rows.single.kcal, 480);
    expect(rows.single.source, 'claude');

    await expectLater(c.read(approveProposalProvider)(p.id!), throwsStateError, reason: 'approving twice is refused');
  });
}
