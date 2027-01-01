import '../../../utils/extensions/date_ext.dart';

/// When a workout is planned (F-WO-10). Optional: most workouts have none.
sealed class WorkoutPlan {
  const WorkoutPlan();

  /// As the AI tools show it.
  Map<String, dynamic> toJson();
}

/// On fixed weekdays, every week.
final class WeekdaysPlan extends WorkoutPlan {
  const WeekdaysPlan({required this.days, required this.since});

  /// 1 = Monday … 7 = Sunday.
  final Set<int> days;

  /// Nothing before this day counts as missed.
  final DateTime since;

  static const names = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

  List<int> get sorted => days.toList()..sort();

  @override
  Map<String, dynamic> toJson() => {
    'type': 'weekdays',
    'weekdays': [for (final d in sorted) names[d - 1]],
  };
}

/// Every [every] days, counted from [start].
final class IntervalPlan extends WorkoutPlan {
  const IntervalPlan({required this.every, required this.start});
  final int every;
  final DateTime start;

  static const maxDays = 60;

  /// The same rhythm, starting on or after [today]: a plan made now has missed nothing.
  IntervalPlan from(DateTime today) {
    final late = start.daysUntil(today);
    return late <= 0 ? this : IntervalPlan(every: every, start: today.addDays((every - late % every) % every));
  }

  @override
  Map<String, dynamic> toJson() => {'type': 'interval', 'every_days': every, 'start': start.dayKey};
}

/// One entry of the [WorkoutOrder]: a workout or a rest day.
final class OrderSlot {
  const OrderSlot({this.workoutId, required this.name}) : isRest = false;
  const OrderSlot.rest() : workoutId = null, name = '', isRest = true;

  /// Null for a workout that isn't saved yet.
  final int? workoutId;
  final String name;
  final bool isRest;

  Map<String, dynamic> toJson() => isRest ? {'rest': true} : {'workout_id': workoutId, 'name': name};
}

/// The repeating order (push → pull → legs → rest), one entry per day. There is one, shared by the workouts in it.
///
/// Only the next entry has a fixed day; all others follow it, so the order can't change when something moves. It waits
/// at a workout until that is done, skipped or moved.
final class WorkoutOrder extends WorkoutPlan {
  const WorkoutOrder({required this.slots, this.next = 0, required this.nextDay});
  final List<OrderSlot> slots;

  /// Index of the entry that comes next, and its day.
  final int next;
  final DateTime nextDay;

  OrderSlot get nextSlot => slots[next];
  bool get hasWorkout => slots.any((s) => !s.isRest);
  bool contains(int? workoutId) => slots.any((s) => !s.isRest && s.workoutId == workoutId);

  WorkoutOrder copyWith({List<OrderSlot>? slots, int? next, DateTime? nextDay}) =>
      WorkoutOrder(slots: slots ?? this.slots, next: next ?? this.next, nextDay: nextDay ?? this.nextDay);

  WorkoutOrder _step(DateTime day) => copyWith(next: (next + 1) % slots.length, nextDay: day);

  /// Moves on over everything that was done, and over rest days that are over. [done] has the days each workout was
  /// done, oldest first.
  WorkoutOrder resolve(Map<int, List<DateTime>> done, DateTime today) {
    if (!hasWorkout) return this;
    var o = this;
    while (true) {
      if (o.nextSlot.isRest) {
        if (!o.nextDay.isBefore(today)) return o;
        o = o._step(o.nextDay.addDays(1));
        continue;
      }
      final at = (done[o.nextSlot.workoutId] ?? const <DateTime>[]).where((d) => !d.isBefore(o.nextDay)).firstOrNull;
      if (at == null) return o;
      // Done late: the rest of the order follows from that day.
      o = o._step(at.addDays(1));
    }
  }

  /// Drops the next workout. The others keep their days; one whose day is over by now is due today.
  WorkoutOrder skipNext(DateTime today) {
    var o = _step(nextDay.addDays(1));
    while (o.nextSlot.isRest && o.nextDay.isBefore(today)) {
      o = o._step(o.nextDay.addDays(1));
    }
    return o.nextDay.isBefore(today) ? o.copyWith(nextDay: today) : o;
  }

  /// Takes out entry [i]. When it was the next one, the following entry takes its place and day.
  WorkoutOrder removeAt(int i) {
    final rest = [...slots]..removeAt(i);
    if (rest.isEmpty) return copyWith(slots: rest, next: 0);
    return copyWith(slots: rest, next: (i < next ? next - 1 : next) % rest.length);
  }

  /// Takes out a workout everywhere; null when no workout is left.
  WorkoutOrder? without(int workoutId) {
    var o = this;
    for (var i = o.slots.length - 1; i >= 0; i--) {
      if (!o.slots[i].isRest && o.slots[i].workoutId == workoutId) o = o.removeAt(i);
    }
    return o.hasWorkout ? o : null;
  }

  /// Moves entry [from] to [to] (its index after removal). The next entry stays the same one.
  WorkoutOrder reorder(int from, int to) {
    final order = [for (var i = 0; i < slots.length; i++) i];
    order.insert(to, order.removeAt(from));
    return copyWith(slots: [for (final i in order) slots[i]], next: order.indexOf(next));
  }

  @override
  Map<String, dynamic> toJson() => {
    'type': 'order',
    'order': [for (final s in slots) s.toJson()],
  };
}
