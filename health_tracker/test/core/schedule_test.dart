import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/core/schedule/domain/schedule_entity.dart';
import 'package:health_tracker/core/schedule/domain/schedule_usecases.dart';
import 'package:health_tracker/core/schedule/domain/workout_plan_entity.dart';

/// January 2027; the 4th is a Monday.
DateTime d(int day) => DateTime(2027, 1, day);

const push = OrderSlot(workoutId: 1, name: 'Push');
const pull = OrderSlot(workoutId: 2, name: 'Pull');
const legs = OrderSlot(workoutId: 3, name: 'Legs');
const rest = OrderSlot.rest();
const names = {1: 'Push', 2: 'Pull', 3: 'Legs'};

void main() {
  List<(String, int, bool)> open(Schedule s, int today) => [
    for (final p in s.open(d(today))) (p.name, p.day.day, p.isMissed(d(today))),
  ];

  group('weekdays', () {
    Schedule s({List<PlanChange> changes = const [], List<DateTime> done = const []}) => Schedule(
      names: names,
      plans: {
        1: WeekdaysPlan(days: {1, 4}, since: d(4)),
      },
      changes: changes,
      done: {1: done},
    );

    test('proposed on its days, missed from the day after, never from before the plan', () {
      expect(open(s(), 4), [('Push', 4, false)]);
      expect(open(s(), 5), [('Push', 4, true)]);
      expect(open(s(), 6), [('Push', 4, true)]);
      expect(open(s(), 7), [('Push', 4, true), ('Push', 7, false)]);
      expect(open(s(), 8), [('Push', 7, true)], reason: 'only the latest one can be missed');
      expect(open(s(), 3), isEmpty);
    });

    test('doing it settles it, on the day or later', () {
      expect(open(s(done: [d(4)]), 4), isEmpty);
      expect(open(s(done: [d(4)]), 5), isEmpty);
      expect(open(s(done: [d(6)]), 6), isEmpty);
      expect(open(s(done: [d(6)]), 7), [('Push', 7, false)]);
    });

    test('skipping and moving touch one workout only', () {
      final skipped = s(
        changes: [PlanChange(workoutId: 1, day: d(7))],
        done: [d(4)],
      );
      expect(open(skipped, 7), isEmpty);
      expect(open(skipped, 8), isEmpty);
      expect(open(skipped, 11), [('Push', 11, false)]);

      final moved = s(
        changes: [PlanChange(workoutId: 1, day: d(4), movedTo: d(6))],
      );
      expect(open(moved, 5), isEmpty);
      expect(open(moved, 6), [('Push', 6, false)]);
      expect(open(moved, 7), [('Push', 6, true), ('Push', 7, false)]);
    });

    test('skipping the latest one does not bring back an older one', () {
      expect(open(s(changes: [PlanChange(workoutId: 1, day: d(7))]), 8), isEmpty);
    });
  });

  group('interval', () {
    Schedule s(int every) => Schedule(
      names: names,
      plans: {2: IntervalPlan(every: every, start: d(2))},
    );

    test('every N days from the first one, also across the end of daylight saving time', () {
      expect(
        [
          for (var i = 1; i <= 12; i++)
            if (s(3).open(d(i)).any((p) => !p.isMissed(d(i)))) i,
        ],
        [2, 5, 8, 11],
      );
      final spring = Schedule(
        names: names,
        plans: {2: IntervalPlan(every: 2, start: DateTime(2027, 3, 27))},
      );
      expect(spring.open(DateTime(2027, 3, 29)).last.day, DateTime(2027, 3, 29));
    });

    test('a long interval stays missed until the next one', () => expect(open(s(20), 21), [('Pull', 2, true)]));

    test('a plan made now keeps the rhythm but has missed nothing', () {
      expect(IntervalPlan(every: 3, start: d(2)).from(d(6)).start, d(8));
      expect(IntervalPlan(every: 3, start: d(2)).from(d(8)).start, d(8));
      expect(IntervalPlan(every: 3, start: d(9)).from(d(8)).start, d(9));
    });
  });

  group('order', () {
    final order = WorkoutOrder(slots: const [push, pull, legs, rest], nextDay: d(4));
    Schedule s(WorkoutOrder o, [Map<int, List<DateTime>> done = const {}]) =>
        Schedule(names: names, order: o, done: done);
    List<(int, String)> days(WorkoutOrder o, int today, [Map<int, List<DateTime>> done = const {}]) => [
      for (final (day, slot) in s(o, done).orderPreview(d(today + 5), today: d(today)))
        (day.day, slot.isRest ? '-' : slot.name),
    ];

    test('one entry per day, then from the start', () {
      expect(days(order, 4), [(4, 'Push'), (5, 'Pull'), (6, 'Legs'), (7, '-'), (8, 'Push'), (9, 'Pull')]);
      final done = {
        1: [d(4)],
        2: [d(5)],
        3: [d(6)],
      };
      expect(open(s(order, done), 7), isEmpty, reason: 'rest');
      expect(open(s(order, done), 8), [('Push', 8, false)]);
    });

    test('waits at a missed workout; doing it late shifts the rest', () {
      for (final today in [5, 6, 10]) {
        expect(open(s(order), today), [('Push', 4, true)]);
      }
      expect(
        days(order, 6, {
          1: [d(6)],
        }).take(3),
        [(7, 'Pull'), (8, 'Legs'), (9, '-')],
      );
    });

    test('a workout done out of turn changes nothing', () {
      expect(
        open(
          s(order, {
            3: [d(4)],
          }),
          4,
        ),
        [('Push', 4, false)],
      );
    });

    test('skip: the others keep their days', () {
      expect(days(order.skipNext(d(4)), 4).first, (5, 'Pull'));
      expect(days(order.skipNext(d(5)), 5).first, (5, 'Pull'));
      expect(days(order.skipNext(d(8)), 8).take(2), [(8, 'Pull'), (9, 'Legs')], reason: 'nothing else becomes missed');
      final beforeRest = order.copyWith(next: 2, nextDay: d(6));
      expect(days(beforeRest.skipNext(d(6)), 6).take(2), [(7, '-'), (8, 'Push')]);
      expect(days(beforeRest.skipNext(d(9)), 9).first, (9, 'Push'), reason: 'the rest day is over');
    });

    test('the same workout twice needs two days', () {
      final twice = WorkoutOrder(slots: const [push, push], nextDay: d(4));
      expect(
        open(
          s(twice, {
            1: [d(4), d(4)],
          }),
          5,
        ),
        [('Push', 5, false)],
      );
    });

    test('editing keeps the next entry', () {
      final o = order.copyWith(next: 1);
      expect(o.reorder(1, 3).nextSlot, pull);
      expect(o.reorder(0, 2).nextSlot, pull);
      expect(o.removeAt(0).nextSlot, pull);
      expect(o.removeAt(1).nextSlot, legs);
      expect(order.copyWith(next: 3).removeAt(3).nextSlot, push);
      expect(o.without(2)!.slots, [push, legs, rest]);
      expect(WorkoutOrder(slots: const [push, rest], nextDay: d(4)).without(1), isNull);
    });
  });

  test('focus: due today, then missed, then the next one; nothing without plans', () {
    Schedule s({WorkoutOrder? order, Map<int, List<DateTime>> done = const {}}) => Schedule(
      names: names,
      plans: {
        1: WeekdaysPlan(days: {1}, since: d(4)),
        2: IntervalPlan(every: 30, start: d(5)),
      },
      order: order,
      done: done,
    );
    (String, int)? focus(Schedule s, int today) => switch (s.focus(d(today))) {
      final p? => (p.name, p.day.day),
      null => null,
    };
    expect(focus(s(), 5), ('Pull', 5), reason: 'due wins over the missed Push');
    expect(focus(s(), 6), ('Push', 4));
    final done = {
      1: [d(4)],
      2: [d(5)],
    };
    expect(focus(s(done: done), 5), ('Push', 11));
    expect(
      focus(
        Schedule(
          names: names,
          order: WorkoutOrder(slots: const [rest, legs], nextDay: d(4)),
        ),
        4,
      ),
      ('Legs', 5),
    );
    expect(const Schedule().focus(d(4)), isNull);
  });

  test('reminders: the morning after each open day, one per day; the order only announces its next workout', () {
    final s = Schedule(
      names: names,
      plans: {
        1: WeekdaysPlan(days: {1, 4}, since: d(4)),
      },
      order: WorkoutOrder(slots: const [rest, legs, pull], nextDay: d(6)),
      done: {
        1: [d(4)],
      },
    );
    List<(DateTime, String)> at(DateTime now) => [
      for (final r in const MissedRemindersUseCase()(s, now: now)) (r.at, r.names.join(' ')),
    ];
    expect(at(DateTime(2027, 1, 5, 20)).take(3), [
      (DateTime(2027, 1, 8, 9), 'Legs Push'),
      (DateTime(2027, 1, 12, 9), 'Push'),
      (DateTime(2027, 1, 15, 9), 'Push'),
    ]);
    expect(at(DateTime(2027, 1, 8, 8)).first.$1, DateTime(2027, 1, 8, 9), reason: 'still to come today');
    expect(at(DateTime(2027, 1, 8, 10)).first.$1, DateTime(2027, 1, 12, 9));
  });
}
