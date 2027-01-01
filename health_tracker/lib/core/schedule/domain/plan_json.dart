import '../../../utils/extensions/date_ext.dart';
import 'workout_plan_entity.dart';

/// Fields of a plan in a proposal. The order also has the day and index of its next entry, which `toJson` leaves out:
/// they change by themselves with every workout.
Map<String, dynamic> planToPayload(WorkoutPlan? p) => {
  'type': 'none',
  ...?p?.toJson(),
  if (p is WorkoutOrder) ...{'start': p.nextDay.dayKey, 'next': p.next},
};

/// Reads normalised fields; null for "none".
WorkoutPlan? planFromPayload(Map<String, dynamic> j) {
  final start = j['start'] == null ? Days.today : Days.parse(j['start'] as String);
  switch (j['type']) {
    case 'weekdays':
      return WeekdaysPlan(
        days: {for (final d in j['weekdays'] as List) WeekdaysPlan.names.indexOf(d as String) + 1},
        since: Days.today,
      );
    case 'interval':
      return IntervalPlan(every: j['every_days'] as int, start: start);
    case 'order':
      return WorkoutOrder(
        slots: [
          for (final s in (j['order'] as List).cast<Map<String, dynamic>>())
            if (s['rest'] == true)
              const OrderSlot.rest()
            else
              OrderSlot(workoutId: s['workout_id'] as int?, name: s['name'] as String),
        ],
        next: j['next'] as int? ?? 0,
        nextDay: start,
      );
    default:
      return null;
  }
}
