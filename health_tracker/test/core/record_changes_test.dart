import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/approvals/data/proposal_committer.dart';
import 'package:health_tracker/core/approvals/data/proposal_repo_impl.dart';
import 'package:health_tracker/core/approvals/domain/proposal_entity.dart';
import 'package:health_tracker/core/approvals/domain/proposal_payloads.dart';
import 'package:health_tracker/core/approvals/domain/record_change_usecases.dart';
import 'package:health_tracker/core/approvals/state/pending_proposals_provider.dart';
import 'package:health_tracker/core/assistant/data/assistant_repo_impl.dart';
import 'package:health_tracker/core/assistant/data/tools/tool_registry.dart';
import 'package:health_tracker/core/assistant/domain/data_access_policy_entity.dart';
import 'package:health_tracker/core/body/data/body_repo_impl.dart';
import 'package:health_tracker/core/body/domain/body_entry_entity.dart';
import 'package:health_tracker/core/nutrition/data/nutrition_repo_impl.dart';
import 'package:health_tracker/core/nutrition/domain/food_log_entry_entity.dart';
import 'package:health_tracker/core/sessions/data/session_repo_impl.dart';
import 'package:health_tracker/core/workouts/data/workout_repo_impl.dart';
import 'package:health_tracker/services/db/app_database.dart';
import 'package:health_tracker/utils/exceptions/app_exception.dart';

import '../helpers/test_container.dart';

final _registry = Provider((ref) => ToolRegistry(ref, ref.watch(assistantRepoProvider)));

void main() {
  late ProviderContainer c;
  late AppDatabase db;
  setUp(() => (c, db) = testContainer());
  tearDown(() => disposeAll(c, db));

  Future<Proposal> propose(String tool, Map<String, dynamic> args) async {
    final r = await c.read(_registry).callTool(tool, args);
    expect(r.isError, isFalse, reason: r.text);
    final Proposal? p = await c.read(proposalRepoProvider).byId(r.proposalId!);
    return p!;
  }

  Future<String> refused(String tool, Map<String, dynamic> args) async {
    final r = await c.read(_registry).callTool(tool, args);
    expect(r.isError, isTrue);
    return r.text;
  }

  Future<int> food(String name, {double kcal = 400}) => c
      .read(nutritionRepoProvider)
      .add(
        FoodLogEntry(
          day: DateTime(2026, 12, 27),
          loggedAt: DateTime(2026, 12, 27, 12, 30),
          meal: Meal.lunch,
          name: name,
          grams: 300,
          macros: Macros(kcal: kcal, protein: 20),
        ),
      );

  /// Three workouts of squats: 100 kg, 105 kg (record), 110 kg (record).
  Future<void> squats() => c
      .read(proposalCommitterProvider)
      .commit(
        ProposalKind.sessionLog,
        ProposalPayloads.normalize(ProposalKind.sessionLog, {
          'sessions': [
            for (final (i, kg) in [100, 105, 110].indexed)
              {
                'name': 'Lower $i',
                'started_at': '2026-11-0${i + 1}T18:00:00',
                'exercises': [
                  {
                    'name': 'Squat',
                    'sets': [
                      {'weight_kg': kg, 'reps': 5},
                    ],
                  },
                ],
              },
          ],
        }),
      );

  Map<String, dynamic> edit(String type, int id, Map<String, dynamic> set) => {
    'changes': [
      {'type': type, 'id': id, 'set': set},
    ],
  };
  Map<String, dynamic> del(String type, List<int> ids) => {
    'items': [
      for (final id in ids) {'type': type, 'id': id},
    ],
  };

  test('an edit shows old and new values and changes nothing before approval', () async {
    final id = await food('Chili');
    final p = await propose('propose_edit', edit('food_entry', id, {'grams': 150, 'kcal': 200, 'name': 'Chili'}));
    expect(p.title, 'Change Chili');
    final item = ProposalPayloads.included(p.payload['items']).single;
    expect(describeChanges(item), [
      (label: 'Amount (g)', before: '300', after: '150'),
      (label: 'Energy (kcal)', before: '400', after: '200'),
    ], reason: 'the unchanged name is left out');
    final repo = c.read(nutritionRepoProvider);
    expect((await repo.byId(id))!.macros.kcal, 400);

    await c.read(approveProposalProvider)(p.id!, editedPayload: p.payload);
    final e = (await repo.byId(id))!;
    expect((e.macros.kcal, e.grams, e.macros.protein, e.meal), (200, 150, 20, Meal.lunch));
    expect(e.loggedAt, DateTime(2026, 12, 27, 12, 30));
  });

  test('a deletion only takes the records the user leaves checked', () async {
    final a = await food('A'), b = await food('B');
    final p = await propose('propose_delete', del('food_entry', [a, b]));
    expect(p.title, 'Delete 2 food entries');
    expect(await db.select(db.foodLog).get(), hasLength(2));
    final items = (p.payload['items'] as List).cast<Map<String, dynamic>>();
    await c.read(approveProposalProvider)(
      p.id!,
      editedPayload: {
        'items': [
          items[0],
          {...items[1], 'include': false},
        ],
      },
    );
    expect((await db.select(db.foodLog).get()).map((r) => r.name), ['B']);
  });

  test('a record that changed meanwhile stops the whole approval', () async {
    final a = await food('A'), b = await food('B');
    final p = await propose('propose_delete', del('food_entry', [a, b]));
    final repo = c.read(nutritionRepoProvider);
    await repo.update((await repo.byId(b))!.copyWith(note: 'edited by hand'));
    await expectLater(c.read(approveProposalProvider)(p.id!), throwsA(isA<ValidationException>()));
    expect(await db.select(db.foodLog).get(), hasLength(2), reason: 'nothing is half done');
    final Proposal? still = await c.read(proposalRepoProvider).byId(p.id!);
    expect(still!.isPending, isTrue);

    await repo.delete(b);
    await expectLater(c.read(approveProposalProvider)(p.id!), throwsA(isA<NotFoundException>()));
  });

  test('deleting an exercise names the logged sets that go with it', () async {
    await squats();
    final id = (await db.select(db.exercises).getSingle()).id;
    final p = await propose('propose_delete', del('exercise', [id]));
    expect(ProposalPayloads.included(p.payload['items']).single['effect'], contains('3 logged sets from 3 workouts'));
    await c.read(approveProposalProvider)(p.id!);
    expect(await db.select(db.setLogs).get(), isEmpty);
    expect(await db.select(db.sessions).get(), hasLength(3));
  });

  test('editing a logged workout replaces its sets and recomputes records', () async {
    await squats();
    final repo = c.read(sessionRepoProvider);
    Future<List<bool>> prs() async => [for (final d in await repo.setsForExercise(1)) d.set.isPr];
    expect(await prs(), [false, true, true]);

    final p = await propose(
      'propose_edit',
      edit('session', 2, {
        'exercises': [
          {
            'name': 'Squat',
            'sets': [
              {'weight_kg': 120, 'reps': 5},
              {'weight_kg': 115, 'reps': 5},
            ],
          },
        ],
      }),
    );
    final before = (await repo.byId(2))!;
    await c.read(approveProposalProvider)(p.id!);
    final after = (await repo.byId(2))!;
    expect(after.sets.map((s) => s.weight), [120, 115]);
    expect(await prs(), [false, true, false, false], reason: '110 kg is no record any more');
    expect(after.kcalBurned, greaterThan(before.kcalBurned!), reason: 'one more set burns more');
  });

  test('workouts, exercises, activities and body entries can be edited', () async {
    await c
        .read(proposalCommitterProvider)
        .commit(
          ProposalKind.workout,
          ProposalPayloads.normalize(ProposalKind.workout, {
            'name': 'Push',
            'exercises': [
              {'name': 'Bench'},
            ],
          }),
        );
    await c.read(nutritionRepoProvider).addActivity(ActivityEntry(day: DateTime(2026, 12, 1), name: 'Walk', kcal: 100));
    await c.read(bodyRepoProvider).upsert(BodyEntry(day: DateTime(2026, 12, 1), weight: 80, waist: 85));

    final p = await propose('propose_edit', {
      'changes': [
        ...edit('workout', 1, {
              'exercises': [
                {'exercise_id': 1, 'name': 'Bench', 'sets': 5, 'reps': 5},
                {'name': 'Dips', 'sets': 3},
              ],
            })['changes']
            as List,
        ...edit('exercise', 1, {'name': 'Bench Press', 'category': 'push'})['changes'] as List,
        ...edit('activity', 1, {'kcal': 150, 'day': '2026-12-02'})['changes'] as List,
        ...edit('body_entry', 1, {'waist_cm': null, 'weight_kg': 79})['changes'] as List,
      ],
    });
    expect(p.title, 'Change 4 records');
    await c.read(approveProposalProvider)(p.id!);

    final w = (await c.read(workoutRepoProvider).byId(1))!;
    expect(w.exercises.map((e) => (e.exercise.name, e.targetSets)), [('Bench Press', 5), ('Dips', 3)]);
    final a = (await c.read(nutritionRepoProvider).activityById(1))!;
    expect((a.name, a.kcal, a.day), ('Walk', 150, DateTime(2026, 12, 2)));
    final b = (await c.read(bodyRepoProvider).byId(1))!;
    expect((b.weight, b.waist), (79, null));
  });

  test('bad requests are refused with a reason for the model', () async {
    final id = await food('A');
    await squats();
    expect(await refused('propose_delete', del('food_entry', [99])), contains('no food_entry with id 99'));
    expect(await refused('propose_delete', del('saved_food', [1])), contains('"type" must be one of'));
    expect(await refused('propose_delete', del('food_entry', [id, id])), contains('twice'));
    expect(await refused('propose_edit', edit('food_entry', id, {'kcal': 400})), contains('nothing would change'));
    expect(await refused('propose_edit', edit('food_entry', id, {'kcal': -5})), contains('out of range'));
    expect(await refused('propose_edit', edit('food_entry', id, {'source': 'x'})), contains('can not be changed'));

    await c.read(assistantRepoProvider).savePolicy(const DataAccessPolicy(shared: {DataCategory.training}));
    expect(await refused('propose_delete', del('food_entry', [id])), contains('Not shared'));
    expect(await db.select(db.proposals).get(), isEmpty);
  });
}
