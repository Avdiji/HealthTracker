import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/approvals/domain/commit_result.dart';
import 'package:health_tracker/core/approvals/domain/proposal_entity.dart';
import 'package:health_tracker/core/approvals/domain/proposal_payloads.dart';
import 'package:health_tracker/core/approvals/domain/proposal_repo.dart';
import 'package:health_tracker/core/approvals/domain/proposal_usecases.dart';
import 'package:health_tracker/core/approvals/state/pending_proposals_provider.dart';
import 'package:health_tracker/core/exercises/domain/exercise_entity.dart';
import 'package:health_tracker/core/exercises/state/exercise_provider.dart';
import 'package:health_tracker/presentation/approvals/proposal_review_screen.dart';
import 'package:health_tracker/presentation/common/widgets/widgets.dart';

import '../helpers/pump_app.dart';

final class _Repo implements ProposalRepo {
  const _Repo(this.proposal);
  final Proposal proposal;
  @override
  Future<Proposal?> byId(int id) async => proposal;
  @override
  dynamic noSuchMethod(Invocation i) => Future<void>.value();
}

final class _Committer implements ProposalCommitter {
  Map<String, dynamic>? saved;
  @override
  Future<CommitResult> commit(
    ProposalKind kind,
    Map<String, dynamic> payload, {
    String source = 'ai',
    String? sourceFile,
  }) async {
    saved = payload;
    return const CommitResult(ProposalKind.intakeTargets);
  }
}

void main() {
  const squat = Exercise(id: 1, name: 'Squat'), plank = Exercise(id: 2, name: 'Plank', trackingType: TrackingType.time);

  Future<_Committer> open(WidgetTester t, ProposalKind kind, Map<String, dynamic> raw) async {
    final p = Proposal(
      id: 1,
      kind: kind,
      payload: ProposalPayloads.normalize(kind, raw),
      title: 'x',
      origin: 'test',
      createdAt: DateTime(2026, 12, 28),
    );
    final committer = _Committer();
    await pumpApp(
      t,
      Builder(
        builder: (context) => TextLink(
          'open',
          onTap: () =>
              Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ProposalReviewScreen(id: 1))),
        ),
      ),
      overrides: [
        proposalByIdProvider.overrideWith((ref, id) => Stream.value(p)),
        exercisesProvider.overrideWith((ref) => Stream.value(const [squat, plank])),
        approveProposalProvider.overrideWithValue(ApproveProposalUseCase(_Repo(p), committer)),
      ],
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    return committer;
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  /// Opens the field called [label] and enters [value].
  Future<void> change(WidgetTester t, String label, String value) async {
    await tap(t, find.widgetWithText(FieldRow, label));
    await t.enterText(find.byType(TextField), value);
    await tap(t, find.text('Done').last);
  }

  Future<void> approve(WidgetTester t) => tap(t, find.text('Approve'));

  testWidgets('a dish: every value and the note, macros follow the amount', (t) async {
    final c = await open(t, ProposalKind.mealLog, {
      'meal': 'lunch',
      'day': '2026-12-27',
      'time': '12:30',
      'dishes': [
        {'name': 'Rice', 'grams': 200, 'kcal': 260, 'protein_g': 5, 'carbs_g': 56, 'fat_g': 1, 'ingredients': 'rice'},
      ],
    });
    expect(find.widgetWithText(FieldRow, 'Day'), findsOneWidget);
    await tap(t, find.byType(ListRow).first);
    await change(t, 'Grams', '100');
    await change(t, 'Name', 'Brown rice');
    await change(t, 'Fat', '2');
    await change(t, 'Note', 'rice, butter');
    await tap(t, find.text('Done'));
    await approve(t);
    final d = (c.saved!['dishes'] as List).single as Map;
    expect((d['name'], d['grams'], d['kcal'], d['carbs_g'], d['fat_g']), ('Brown rice', 100, 130, 28, 2));
    expect(d['ingredients'], 'rice, butter');
  });

  testWidgets('a workout: title, notes, targets, and exercises can go', (t) async {
    final c = await open(t, ProposalKind.workout, {
      'name': 'Legs',
      'exercises': [
        {'exercise_id': 1, 'name': 'Squat', 'sets': 3, 'reps': 5, 'weight_kg': 100},
        {'exercise_id': 2, 'name': 'Plank', 'sets': 3, 'duration_sec': 60},
        {'name': 'Lunge', 'sets': 2, 'reps': 8},
      ],
    });
    await change(t, 'Name', 'Leg day');
    expect(find.text('Leg day'), findsNWidgets(2), reason: 'the title follows');
    await change(t, 'Notes', 'Slow');
    await tap(t, find.text('Squat'));
    await change(t, 'Sets', '5');
    await change(t, 'Weight', '102.5');
    await tap(t, find.text('Done'));
    expect(find.text('5 × 5 · 102.5 kg'), findsOneWidget);
    await tap(t, find.text('Plank'));
    expect(find.widgetWithText(FieldRow, 'Weight'), findsNothing, reason: 'tracked by time');
    await change(t, 'Time', '90');
    await tap(t, find.text('Done'));
    await tap(t, find.text('Lunge'));
    await change(t, 'Equipment', 'dumbbells');
    await tap(t, find.text('Done'));
    await tap(t, find.byTooltip('Delete Plank'));
    await approve(t);
    expect((c.saved!['name'], c.saved!['notes']), ('Leg day', 'Slow'));
    final list = (c.saved!['exercises'] as List).cast<Map<String, dynamic>>();
    expect(list.map((e) => (e['name'], e['sets'], e['reps'], e['weight_kg'])), [
      ('Squat', 5, 5, 102.5),
      ('Lunge', 2, 8, null),
    ]);
    expect(list.last['equipment'], 'dumbbells');
  });

  testWidgets('a logged exercise: sets can be changed, added and removed', (t) async {
    final c = await open(t, ProposalKind.sessionLog, {
      'sessions': [
        {
          'started_at': '2026-12-27T18:00:00',
          'exercises': [
            {
              'exercise_id': 1,
              'name': 'Squat',
              'sets': [
                {'weight_kg': 100, 'reps': 5},
                {'weight_kg': 90, 'reps': 8},
              ],
            },
          ],
        },
      ],
    });
    expect(find.text('Squat'), findsWidgets, reason: 'goes by the name of its exercise');
    await tap(t, find.byType(ListRow).first);
    await change(t, 'Burned', '200');
    await tap(t, find.byType(ListRow).first);
    await tap(t, find.textContaining('Add set'));
    await tap(t, find.byTooltip('Delete Set 1'));
    await tap(t, find.text('Set 1'));
    await tap(t, find.byType(StepButton).at(1));
    await tap(t, find.byType(StepButton).at(1));
    await tap(t, find.text('Done').last);
    await tap(t, find.text('Done'));
    await tap(t, find.text('Done'));
    await approve(t);
    final s = (c.saved!['sessions'] as List).single as Map;
    expect(s['kcal_burned'], 200);
    final sets = ((s['exercises'] as List).single as Map)['sets'] as List;
    expect(sets.map((x) => ((x as Map)['weight_kg'], x['reps'])), [(95, 8), (90, 8)]);
  });

  testWidgets('a change to a record: other fields too, and taking a change back drops it', (t) async {
    final c = await open(t, ProposalKind.edit, {
      'items': [
        {
          'type': 'body_entry',
          'id': 3,
          'label': 'Body',
          'before': {'id': 3, 'date': '2026-12-01', 'weight_kg': 80.0, 'waist_cm': 85.0},
          'set': {'weight_kg': 79.0},
        },
      ],
    });
    await tap(t, find.byType(ListRow).first);
    await change(t, 'Waist', '84');
    await change(t, 'Weight', '80');
    await change(t, 'Note', 'morning');
    await tap(t, find.text('Done'));
    await approve(t);
    expect(((c.saved!['items'] as List).single as Map)['set'], {'waist_cm': 84.0, 'note': 'morning'});
  });

  testWidgets('targets: carbs can be cleared; leaving asks before edits are lost', (t) async {
    final c = await open(t, ProposalKind.intakeTargets, {'kcal': 2500, 'protein_g': 150, 'carbs_g': 300});
    await change(t, 'Carbs · optional', '');
    await change(t, 'Energy', '2400');
    await tap(t, find.textContaining('Back'));
    expect(find.text('Discard changes?'), findsOneWidget);
    await tap(t, find.text('Keep editing'));
    await approve(t);
    expect((c.saved!['kcal'], c.saved!['carbs_g']), (2400, null));
  });
}
