import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/approvals/domain/proposal_entity.dart';
import 'package:health_tracker/core/approvals/state/pending_proposals_provider.dart';

import '../helpers/test_container.dart';

void main() {
  const meal = {
    'meal': 'dinner',
    'dishes': [
      {'name': 'Chili con carne with rice', 'grams': 550, 'kcal': 675, 'protein_g': 40, 'ingredients': 'beef, beans'},
      {'name': 'Beer', 'kcal': 210, 'save': true},
    ],
  };

  test('nothing is saved before approval; approve writes one entry per dish, reject does not', () async {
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

    // Approved unchanged: Claude's "save" is ignored, so nothing goes to the saved list.
    await c.read(approveProposalProvider)(p.id!);
    final rows = await db.select(db.foodLog).get();
    expect(rows.map((r) => r.name), ['Chili con carne with rice', 'Beer']);
    expect(rows.first.kcal, 675);
    expect(rows.first.note, 'beef, beans');
    expect(rows.first.source, 'claude');
    expect(await db.select(db.savedFoods).get(), isEmpty);

    await expectLater(c.read(approveProposalProvider)(p.id!), throwsStateError, reason: 'approving twice is refused');
  });

  test('the user leaves a dish out and saves another for later', () async {
    final (c, db) = testContainer();
    addTearDown(() => disposeAll(c, db));
    final p = await c.read(createProposalProvider)(
      kind: ProposalKind.mealLog,
      payload: meal,
      origin: 'propose_meal_log',
    );
    final dishes = (p.payload['dishes'] as List).cast<Map<String, dynamic>>();
    final edited = {
      ...p.payload,
      'dishes': [
        {...dishes[0], 'save': true},
        {...dishes[1], 'include': false},
      ],
    };
    await c.read(approveProposalProvider)(p.id!, editedPayload: edited);
    final rows = await db.select(db.foodLog).get();
    expect(rows.single.name, 'Chili con carne with rice');
    final saved = await db.select(db.savedFoods).getSingle();
    expect(saved.name, 'Chili con carne with rice');
    expect(saved.grams, 550);
    expect(saved.source, 'claude');
  });
}
