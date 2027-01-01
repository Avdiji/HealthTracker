import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/config/routes.dart';
import 'package:health_tracker/core/assistant/state/assistant_provider.dart';
import 'package:health_tracker/core/schedule/data/schedule_repo_impl.dart';
import 'package:health_tracker/core/schedule/domain/schedule_entity.dart';
import 'package:health_tracker/core/schedule/domain/schedule_repo.dart';
import 'package:health_tracker/core/schedule/domain/workout_plan_entity.dart';
import 'package:health_tracker/core/sessions/state/active_session_provider.dart';
import 'package:health_tracker/core/sessions/state/session_history_provider.dart';
import 'package:health_tracker/core/workouts/domain/workout_entity.dart';
import 'package:health_tracker/core/workouts/state/workout_provider.dart';
import 'package:health_tracker/presentation/common/widgets/widgets.dart';
import 'package:health_tracker/presentation/train/train_screen.dart';
import 'package:health_tracker/presentation/train/widgets/workout_views.dart';
import 'package:health_tracker/presentation/workouts/plan_screen.dart';
import 'package:health_tracker/presentation/workouts/planned_actions.dart';
import 'package:health_tracker/utils/extensions/date_ext.dart';

import '../helpers/pump_app.dart';

final class _FakeRepo implements ScheduleRepo {
  _FakeRepo([this.schedule = const Schedule()]);
  final Schedule schedule;
  final changes = <PlanChange>[];
  final orders = <WorkoutOrder?>[];

  @override
  Stream<Schedule> watch() => Stream.value(schedule);
  @override
  Future<Schedule> get() async => schedule;
  @override
  Future<void> savePlan(int workoutId, WorkoutPlan? plan) async {}
  @override
  Future<void> saveOrder(WorkoutOrder? order) async => orders.add(order);
  @override
  Future<void> saveChange(PlanChange change) async => changes.add(change);
}

void main() {
  final today = Days.today;

  Future<(WorkoutPlan?,)?> openScreen(WidgetTester t, PlanScreen screen) =>
      Routes.push<(WorkoutPlan?,)>(t.element(find.text('open')), screen);

  testWidgets('weekdays: at least one, then the plan comes back', (t) async {
    final repo = _FakeRepo();
    await pumpApp(t, const Text('open'), overrides: [scheduleRepoProvider.overrideWithValue(repo)]);
    final result = openScreen(
      t,
      const PlanScreen(
        title: 'Push',
        workout: OrderSlot(name: 'Push'),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Weekdays'));
    await t.pumpAndSettle();
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();
    expect(find.text('Pick at least one day.'), findsOneWidget);
    // The message covers the button for a moment.
    await t.pump(const Duration(seconds: 4));
    await t.pumpAndSettle();
    await t.tap(find.text('Mon'));
    await t.tap(find.text('Thu'));
    await t.pump();
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();
    expect(((await result)!.$1! as WeekdaysPlan).days, {1, 4});
  });

  testWidgets('order: this workout joins it, rest days can be added, any entry can be next', (t) async {
    final repo = _FakeRepo(
      Schedule(
        names: const {1: 'Push'},
        order: WorkoutOrder(
          slots: const [OrderSlot(workoutId: 1, name: 'Push')],
          nextDay: today,
        ),
      ),
    );
    await pumpApp(
      t,
      Consumer(
        builder: (_, ref, _) {
          ref.watch(workoutsProvider);
          return const Text('open');
        },
      ),
      overrides: [
        scheduleRepoProvider.overrideWithValue(repo),
        workoutsProvider.overrideWith((ref) => Stream.value([const Workout(id: 1, name: 'Push')])),
      ],
    );
    final result = openScreen(
      t,
      const PlanScreen(
        title: 'Pull',
        workout: OrderSlot(name: 'Pull'),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Order'));
    await t.pumpAndSettle();
    await t.tap(find.text('＋ Add rest day'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(ListRow, 'Pull'));
    await t.pumpAndSettle();
    expect(find.text('Next: Pull'), findsOneWidget);
    await t.tap(find.descendant(of: find.widgetWithText(ListRow, 'Push'), matching: find.byIcon(CupertinoIcons.trash)));
    await t.pumpAndSettle();
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();
    final o = (await result)!.$1! as WorkoutOrder;
    expect(o.slots.map((s) => s.isRest ? '-' : s.name), ['Pull', '-']);
    expect((o.nextSlot.name, o.nextDay), ('Pull', today));
  });

  group('Train opens with', () {
    Future<void> pump(WidgetTester t, Schedule schedule) => pumpApp(
      t,
      const TrainScreen(),
      overrides: [
        scheduleRepoProvider.overrideWithValue(_FakeRepo(schedule)),
        workoutsProvider.overrideWith(
          (ref) => Stream.value([const Workout(id: 1, name: 'Push'), const Workout(id: 2, name: 'Pull')]),
        ),
        runningSessionProvider.overrideWith((ref) => Stream.value(null)),
        workoutLastDoneProvider.overrideWithValue({1: today}),
        assistantAvailableProvider.overrideWithValue(false),
      ],
    );
    String hero(WidgetTester t) => t.widget<WorkoutHero>(find.byType(WorkoutHero)).title;
    Schedule pull(DateTime start) => Schedule(
      names: const {2: 'Pull'},
      plans: {2: IntervalPlan(every: 5, start: start)},
    );

    testWidgets('the workout due today, not the last one', (t) async {
      await pump(t, pull(today));
      expect(hero(t), 'Pull');
      expect(find.text('PLANNED FOR TODAY'), findsOneWidget);
    });

    testWidgets('the next planned one when nothing is due', (t) async {
      await pump(t, pull(today.addDays(2)));
      expect(hero(t), 'Pull');
      expect(find.text('Next planned · ${DateFmt.dayLong(today.addDays(2))}'.toUpperCase()), findsOneWidget);
    });

    testWidgets('the last one without any plans', (t) async {
      await pump(t, const Schedule());
      expect(hero(t), 'Push');
    });
  });

  testWidgets('a missed workout can be skipped or moved', (t) async {
    final repo = _FakeRepo();
    final missed = PlannedWorkout(
      workoutId: 1,
      name: 'Push',
      day: today.addDays(-1),
      planDay: today.addDays(-1),
      inOrder: false,
    );
    await pumpApp(t, PlannedEvent(missed, canStart: true), overrides: [scheduleRepoProvider.overrideWithValue(repo)]);
    expect(find.text('Missed · ${DateFmt.dayLong(today.addDays(-1))}'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
    await t.tap(find.text('Skip'));
    await t.pumpAndSettle();
    expect((repo.changes.single.day, repo.changes.single.movedTo), (today.addDays(-1), null));
    await t.tap(find.text('Move'));
    await t.pumpAndSettle();
    await t.tap(find.text('OK'));
    await t.pumpAndSettle();
    expect(repo.changes.last.movedTo, today);
  });
}
