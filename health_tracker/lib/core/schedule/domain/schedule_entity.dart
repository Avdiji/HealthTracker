import 'dart:math' as math;

import '../../../utils/extensions/date_ext.dart';
import 'workout_plan_entity.dart';

/// A planned workout that was skipped or moved. Only for weekday and interval plans; the order just moves on.
final class PlanChange {
  const PlanChange({required this.workoutId, required this.day, this.movedTo});
  final int workoutId;

  /// The day the plan had for it.
  final DateTime day;

  /// Null: skipped.
  final DateTime? movedTo;
}

/// One workout on one day, as the plan wants it.
final class PlannedWorkout {
  const PlannedWorkout({
    required this.workoutId,
    required this.name,
    required this.day,
    required this.planDay,
    required this.inOrder,
  });

  final int workoutId;
  final String name;

  /// When it is due, after moving it.
  final DateTime day;

  /// The day the plan had for it.
  final DateTime planDay;
  final bool inOrder;

  bool isMissed(DateTime today) => day.isBefore(today);
}

/// Every plan together with what was done: knows what is due, missed and coming up (F-WO-10 … F-WO-12).
final class Schedule {
  const Schedule({
    this.names = const {},
    this.plans = const {},
    this.changes = const [],
    this.order,
    this.done = const {},
  });

  final Map<int, String> names;

  /// Weekday and interval plans by workout id.
  final Map<int, WorkoutPlan> plans;
  final List<PlanChange> changes;

  /// As stored, see [currentOrder].
  final WorkoutOrder? order;

  /// Days on which each workout was done, oldest first.
  final Map<int, List<DateTime>> done;

  WorkoutOrder? currentOrder(DateTime today) => order?.resolve(done, today);

  /// The plan of one workout.
  WorkoutPlan? planOf(int workoutId, DateTime today) =>
      plans[workoutId] ?? ((order?.contains(workoutId) ?? false) ? currentOrder(today) : null);

  /// What to propose on [today]: missed workouts first, then the ones due.
  List<PlannedWorkout> open(DateTime today) {
    final out = <PlannedWorkout>[];
    for (final MapEntry(key: id, value: plan) in plans.entries) {
      final events = _events(id, plan, today.addDays(-_lookBack(plan)), today);
      // Only the latest one can be missed: a newer one takes the place of the older.
      final last = events.where((e) => e.$1.day.isBefore(today)).lastOrNull;
      if (last != null && !last.$2 && !_doneSince(id, last.$1.day)) out.add(last.$1);
      final due = events.where((e) => e.$1.day.isSameDay(today) && !e.$2).firstOrNull;
      if (due != null && !_doneSince(id, today)) out.add(due.$1);
    }
    final next = _nextInOrder(today);
    if (next != null && !next.day.isAfter(today)) out.add(next);
    return _sorted(out);
  }

  /// Everything still to do from [from] to [to]. Of the order only the next workout: it waits until that is settled.
  List<PlannedWorkout> upcoming(DateTime from, DateTime to, {required DateTime today}) {
    final next = _nextInOrder(today);
    return _sorted([
      for (final MapEntry(key: id, value: plan) in plans.entries)
        for (final (p, skipped) in _events(id, plan, from.addDays(-_lookBack(plan)), to))
          if (!skipped && !p.day.isBefore(from) && !_doneSince(id, p.day)) p,
      if (next != null && !next.day.isBefore(from) && !next.day.isAfter(to)) next,
    ]);
  }

  /// The one workout to put first: due today, else missed, else the next one coming up. Null without plans.
  PlannedWorkout? focus(DateTime today) {
    final now = open(today);
    return now.where((p) => !p.isMissed(today)).firstOrNull ??
        now.firstOrNull ??
        // A year: as far as a first day or a move can be picked.
        upcoming(today.addDays(1), today.addDays(366), today: today).firstOrNull;
  }

  /// The days of the whole order until [to], if everything goes to plan.
  List<(DateTime, OrderSlot)> orderPreview(DateTime to, {required DateTime today}) {
    final o = currentOrder(today);
    if (o == null || !o.hasWorkout) return const [];
    return [
      for (var i = 0, d = o.nextDay; !d.isAfter(to); i++, d = d.addDays(1)) (d, o.slots[(o.next + i) % o.slots.length]),
    ];
  }

  PlannedWorkout? _nextInOrder(DateTime today) {
    final o = currentOrder(today);
    if (o == null || !o.hasWorkout) return null;
    var i = o.next, day = o.nextDay;
    while (o.slots[i].isRest) {
      i = (i + 1) % o.slots.length;
      day = day.addDays(1);
    }
    final s = o.slots[i];
    return PlannedWorkout(workoutId: s.workoutId!, name: s.name, day: day, planDay: day, inOrder: true);
  }

  static int _lookBack(WorkoutPlan p) => p is IntervalPlan ? math.max(p.every, 7) : 7;

  bool _doneSince(int id, DateTime day) => (done[id] ?? const []).any((d) => !d.isBefore(day));

  /// The planned days of one workout that end up in [from] … [to], and whether they were skipped; oldest first.
  List<(PlannedWorkout, bool)> _events(int id, WorkoutPlan plan, DateTime from, DateTime to) {
    final moved = {for (final c in changes.where((c) => c.workoutId == id)) c.day: c};
    final days = {
      ...moved.keys,
      for (final d in Days.range(from, to))
        if (_isPlanned(plan, d)) d,
    };
    final out = [
      for (final d in days)
        (
          PlannedWorkout(workoutId: id, name: names[id] ?? '', day: moved[d]?.movedTo ?? d, planDay: d, inOrder: false),
          moved.containsKey(d) && moved[d]!.movedTo == null,
        ),
    ].where((e) => !e.$1.day.isBefore(from) && !e.$1.day.isAfter(to)).toList();
    return out..sort((a, b) => a.$1.day.compareTo(b.$1.day));
  }

  static bool _isPlanned(WorkoutPlan plan, DateTime d) => switch (plan) {
    WeekdaysPlan(:final days, :final since) => !d.isBefore(since) && days.contains(d.weekday),
    IntervalPlan(:final every, :final start) => !d.isBefore(start) && start.daysUntil(d) % every == 0,
    WorkoutOrder() => false,
  };

  static List<PlannedWorkout> _sorted(List<PlannedWorkout> l) => l
    ..sort((a, b) {
      final day = a.day.compareTo(b.day);
      return day != 0 ? day : a.name.compareTo(b.name);
    });
}
