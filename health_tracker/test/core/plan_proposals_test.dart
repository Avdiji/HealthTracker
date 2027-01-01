import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/approvals/data/proposal_repo_impl.dart';
import 'package:health_tracker/core/approvals/domain/proposal_entity.dart';
import 'package:health_tracker/core/approvals/state/pending_proposals_provider.dart';
import 'package:health_tracker/core/assistant/data/assistant_repo_impl.dart';
import 'package:health_tracker/core/assistant/data/tools/tool_registry.dart';
import 'package:health_tracker/core/assistant/domain/data_access_policy_entity.dart';
import 'package:health_tracker/core/schedule/data/schedule_repo_impl.dart';
import 'package:health_tracker/core/schedule/domain/schedule_entity.dart';
import 'package:health_tracker/core/schedule/domain/workout_plan_entity.dart';
import 'package:health_tracker/core/schedule/state/schedule_provider.dart';
import 'package:health_tracker/core/sessions/data/session_repo_impl.dart';
import 'package:health_tracker/core/sessions/domain/session_entity.dart';
import 'package:health_tracker/core/workouts/data/workout_repo_impl.dart';
import 'package:health_tracker/core/workouts/domain/workout_entity.dart';
import 'package:health_tracker/l10n/proposal_text.dart';
import 'package:health_tracker/services/backup/json_backup_service.dart';
import 'package:health_tracker/services/db/app_database.dart';
import 'package:health_tracker/utils/exceptions/app_exception.dart';
import 'package:health_tracker/utils/extensions/date_ext.dart';

import '../helpers/test_container.dart';

final _registry = Provider((ref) => ToolRegistry(ref, ref.watch(assistantRepoProvider)));

void main() {
  late ProviderContainer c;
  late AppDatabase db;
  late int push, pull, legs;
  final today = Days.today;

  setUp(() async {
    (c, db) = testContainer();
    final w = c.read(workoutRepoProvider);
    push = await w.save(const Workout(name: 'Push'));
    pull = await w.save(const Workout(name: 'Pull'));
    legs = await w.save(const Workout(name: 'Legs'));
  });
  tearDown(() => disposeAll(c, db));

  Future<Schedule> schedule() => c.read(scheduleRepoProvider).get();
  Future<List<String>> open() async => [for (final p in (await schedule()).open(today)) p.name];
  WorkoutOrder order([DateTime? day]) => WorkoutOrder(
    slots: [
      OrderSlot(workoutId: push, name: 'Push'),
      OrderSlot(workoutId: pull, name: 'Pull'),
      const OrderSlot.rest(),
      OrderSlot(workoutId: legs, name: 'Legs'),
    ],
    nextDay: day ?? today,
  );

  Future<Proposal> propose(List<Map<String, dynamic>> plans) async {
    final r = await c.read(_registry).callTool('propose_workout_plan', {'plans': plans});
    expect(r.isError, isFalse, reason: r.text);
    return (await c.read(proposalRepoProvider).byId(r.proposalId!))!;
  }

  Future<String> refused(List<Map<String, dynamic>> plans) async {
    final r = await c.read(_registry).callTool('propose_workout_plan', {'plans': plans});
    expect(r.isError, isTrue);
    return r.text;
  }

  group('repository', () {
    test('a workout has one plan; joining the order replaces it and leaving keeps the order', () async {
      final save = c.read(savePlanProvider);
      await save(push, WeekdaysPlan(days: {today.weekday}, since: today));
      expect(await open(), ['Push']);
      await save(push, order());
      expect((await schedule()).plans, isEmpty);
      expect(await open(), ['Push']);
      await save(push, null);
      final o = (await schedule()).order!;
      expect((o.slots.length, o.nextSlot.name, o.nextDay), (3, 'Pull', today));
    });

    test('a finished workout settles it, deleting it brings it back; a running one does not count', () async {
      await c.read(savePlanProvider)(push, order());
      final sessions = c.read(sessionRepoProvider);
      final id = await sessions.insert(Session(name: 'Push', workoutId: push, startedAt: DateTime.now()));
      expect(await open(), ['Push']);
      await sessions.update((await sessions.byId(id))!.copyWith(endedAt: DateTime.now()));
      expect(await open(), isEmpty);
      final next = (await schedule()).currentOrder(today)!;
      expect((next.nextSlot.name, next.nextDay), ('Pull', today.addDays(1)));
      await sessions.delete(id);
      expect(await open(), ['Push']);
    });

    test('skip and move in the order; a late tap on something settled does nothing', () async {
      await c.read(savePlanProvider)(push, order(today.addDays(-1)));
      final missed = (await schedule()).open(today).single;
      expect(missed.isMissed(today), isTrue);
      await c.read(movePlannedProvider)(missed, today.addDays(2));
      var o = (await schedule()).order!;
      expect((o.nextSlot.name, o.nextDay), ('Push', today.addDays(2)));
      await c.read(skipPlannedProvider)(missed);
      o = (await schedule()).order!;
      expect(o.nextSlot.name, 'Push');
      await c.read(movePlannedProvider)(
        (await schedule()).upcoming(today, today.addDays(5), today: today).first,
        today,
      );
      await c.read(skipPlannedProvider)((await schedule()).open(today).single);
      o = (await schedule()).order!;
      expect((o.nextSlot.name, o.nextDay), ('Pull', today.addDays(1)));
    });

    test('skip and move a weekday plan; moving twice keeps one entry', () async {
      await c.read(savePlanProvider)(push, WeekdaysPlan(days: {today.weekday}, since: today));
      final due = (await schedule()).open(today).single;
      await c.read(movePlannedProvider)(due, today.addDays(1));
      expect(await open(), isEmpty);
      await c.read(movePlannedProvider)(due, today);
      expect(await open(), ['Push']);
      await c.read(skipPlannedProvider)(due);
      expect(await open(), isEmpty);
      expect(await db.select(db.planChanges).get(), hasLength(1));
    });

    test('deleting a workout takes it out of the order, which goes on with the next', () async {
      await c.read(savePlanProvider)(push, order());
      await c.read(workoutRepoProvider).delete(push);
      final o = (await schedule()).order!;
      expect((o.slots.length, o.nextSlot.name, o.nextDay), (3, 'Pull', today));
      await c.read(workoutRepoProvider).delete(pull);
      await c.read(workoutRepoProvider).delete(legs);
      expect(await db.select(db.orderSlots).get(), isEmpty, reason: 'no order of rest days only');
    });

    test('backup: replace restores plans; merge keeps the order on the phone', () async {
      await c.read(savePlanProvider)(push, order());
      await c.read(savePlanProvider)(legs, IntervalPlan(every: 3, start: today));
      await c.read(skipPlannedProvider)((await schedule()).open(today).firstWhere((p) => p.name == 'Legs'));
      final tables = JsonBackupService.parse(jsonEncode(await c.read(jsonBackupServiceProvider).export()));

      final (b, dbB) = testContainer();
      addTearDown(() => disposeAll(b, dbB));
      Future<Map<String, dynamic>?> copy() async => (await b.read(scheduleRepoProvider).get()).order?.toJson();
      // Another id for the same workout: merging has to follow it.
      await b.read(workoutRepoProvider).save(const Workout(name: 'Other'));
      final pullB = await b.read(workoutRepoProvider).save(const Workout(name: 'Pull'));
      await b.read(jsonBackupServiceProvider).import(tables, ImportMode.merge);
      final merged = await b.read(scheduleRepoProvider).get();
      expect(merged.order!.slots.map((s) => s.name), ['Push', 'Pull', '']);
      expect(merged.order!.slots[1].workoutId, pullB);
      expect(merged.plans.values.single, isA<IntervalPlan>());
      expect(merged.changes, hasLength(1));
      final before = await copy();
      await b.read(jsonBackupServiceProvider).import(tables, ImportMode.merge);
      expect(await copy(), before);

      await b.read(jsonBackupServiceProvider).import(tables, ImportMode.replace);
      expect(await copy(), (await schedule()).order!.toJson());
    });
  });

  group('AI', () {
    test('a plan is only saved after approval', () async {
      final p = await propose([
        {
          'type': 'weekdays',
          'workout_id': push,
          'weekdays': ['Thursday', 'mon'],
        },
      ]);
      expect(planText((p.payload['plans'] as List).single as Map<String, dynamic>), 'Mon, Thu');
      expect((await schedule()).plans, isEmpty);
      await c.read(approveProposalProvider)(p.id!, editedPayload: p.payload);
      expect(((await schedule()).plans[push]! as WeekdaysPlan).days, {1, 4});
    });

    test('creates, replaces and removes; the review names what the order replaces', () async {
      await c.read(savePlanProvider)(pull, IntervalPlan(every: 3, start: today));
      final p = await propose([
        {
          'type': 'order',
          'start': today.addDays(1).dayKey,
          'order': [
            {'workout_id': push},
            {'name': 'pull'},
            {'rest': true},
          ],
        },
      ]);
      final item = (p.payload['plans'] as List).single as Map<String, dynamic>;
      expect(item['replaces'], ['Pull']);
      expect(planText(item), 'Push → Pull → Rest day');
      await c.read(approveProposalProvider)(p.id!);
      final s = await schedule();
      expect((s.plans.length, s.order!.nextDay), (0, today.addDays(1)));

      final off = await propose([
        {'type': 'none', 'workout_id': push},
      ]);
      expect(planBefore((off.payload['plans'] as List).single as Map<String, dynamic>), 'In order');
      await c.read(approveProposalProvider)(off.id!);
      expect((await schedule()).order!.slots.map((x) => x.name), ['Pull', '']);
    });

    test('a plan that changed meanwhile stops the approval', () async {
      final p = await propose([
        {'type': 'interval', 'workout_id': push, 'every_days': 2},
      ]);
      await c.read(savePlanProvider)(push, IntervalPlan(every: 5, start: today));
      await expectLater(c.read(approveProposalProvider)(p.id!), throwsA(isA<ValidationException>()));
      expect(((await schedule()).plans[push]! as IntervalPlan).every, 5);
    });

    test('workouts that wait for approval can be planned by name, after they are approved', () async {
      final w = await c.read(_registry).callTool('propose_workout', {
        'name': 'Core',
        'exercises': [
          {'name': 'Plank'},
        ],
      });
      final p = await propose([
        {
          'type': 'weekdays',
          'name': 'core',
          'weekdays': ['sat'],
        },
      ]);
      await expectLater(c.read(approveProposalProvider)(p.id!), throwsA(isA<NotFoundException>()));
      await c.read(approveProposalProvider)(w.proposalId!);
      await c.read(approveProposalProvider)(p.id!);
      expect((await schedule()).plans, hasLength(1));
    });

    test('bad requests are refused with a reason for the model', () async {
      expect(await refused([]), contains('must not be empty'));
      expect(
        await refused([
          {'type': 'none', 'workout_id': push},
        ]),
        contains('nothing would change'),
      );
      expect(
        await refused([
          {'type': 'interval', 'workout_id': push, 'every_days': 0},
        ]),
        contains('1 – 60'),
      );
      expect(
        await refused([
          {
            'type': 'weekdays',
            'workout_id': push,
            'weekdays': ['someday'],
          },
        ]),
        contains('must be some of'),
      );
      expect(
        await refused([
          {'type': 'interval', 'name': 'Yoga', 'every_days': 2},
        ]),
        contains('no workout called'),
      );
      expect(
        await refused([
          {
            'type': 'order',
            'order': ['rest'],
          },
        ]),
        contains('at least one workout'),
      );
      await c.read(assistantRepoProvider).savePolicy(const DataAccessPolicy(shared: {DataCategory.body}));
      expect(
        await refused([
          {'type': 'interval', 'workout_id': push, 'every_days': 2},
        ]),
        contains('Not shared'),
      );
    });

    test('list_workouts shows plans, the order and the next days', () async {
      await c.read(savePlanProvider)(push, order(today.addDays(-1)));
      final r = await c.read(_registry).callTool('list_workouts', {});
      final j = jsonDecode(r.text) as Map<String, dynamic>;
      expect((j['workouts'] as List).map((w) => (w as Map)['plan']), everyElement({'type': 'order'}));
      expect((j['missed'] as List).single, {'workout_id': push, 'name': 'Push', 'day': today.addDays(-1).dayKey});
      expect(j['order'], hasLength(4));
    });
  });
}
