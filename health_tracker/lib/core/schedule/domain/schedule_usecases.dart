import '../../../utils/exceptions/app_exception.dart';
import '../../../utils/extensions/date_ext.dart';
import 'schedule_entity.dart';
import 'schedule_repo.dart';
import 'workout_plan_entity.dart';

/// Checks a plan before it is used. Shared by the plan screen and proposals.
void checkPlan(WorkoutPlan? p) {
  switch (p) {
    case WeekdaysPlan(:final days) when days.isEmpty:
      throw const ValidationException('Pick at least one weekday.', code: ErrorCode.planNoDay);
    case WorkoutOrder(:final hasWorkout) when !hasWorkout:
      throw const ValidationException('The order needs at least one workout.', code: ErrorCode.planNoWorkout);
    default:
  }
}

final class SavePlanUseCase {
  const SavePlanUseCase(this._repo);
  final ScheduleRepo _repo;

  /// Entries of the order without an id are this (just saved) workout.
  Future<void> call(int workoutId, WorkoutPlan? plan) {
    checkPlan(plan);
    return _repo.savePlan(workoutId, switch (plan) {
      WorkoutOrder(:final slots) => plan.copyWith(
        slots: [
          for (final s in slots) s.isRest || s.workoutId != null ? s : OrderSlot(workoutId: workoutId, name: s.name),
        ],
      ),
      WeekdaysPlan(:final days) => WeekdaysPlan(days: days, since: Days.today),
      IntervalPlan() => plan.from(Days.today),
      null => null,
    });
  }
}

/// Drops one planned workout. Everything else keeps its day.
final class SkipPlannedUseCase {
  const SkipPlannedUseCase(this._repo);
  final ScheduleRepo _repo;

  Future<void> call(PlannedWorkout p, {DateTime? now}) async {
    if (!p.inOrder) return _repo.saveChange(PlanChange(workoutId: p.workoutId, day: p.planDay));
    final today = (now ?? DateTime.now()).dateOnly;
    final o = (await _repo.get()).currentOrder(today);
    // Done or changed meanwhile.
    if (o == null || o.nextSlot.workoutId != p.workoutId || !o.nextDay.isSameDay(p.day)) return;
    await _repo.saveOrder(o.skipNext(today));
  }
}

/// Moves one planned workout to another day. In the order, everything after it moves along.
final class MovePlannedUseCase {
  const MovePlannedUseCase(this._repo);
  final ScheduleRepo _repo;

  Future<void> call(PlannedWorkout p, DateTime to, {DateTime? now}) async {
    if (!p.inOrder) {
      return _repo.saveChange(PlanChange(workoutId: p.workoutId, day: p.planDay, movedTo: to.dateOnly));
    }
    final o = (await _repo.get()).currentOrder((now ?? DateTime.now()).dateOnly);
    if (o == null || o.nextSlot.workoutId != p.workoutId || !o.nextDay.isSameDay(p.day)) return;
    await _repo.saveOrder(o.copyWith(nextDay: to.dateOnly));
  }
}

/// A notification about workouts that were missed the day before.
typedef MissedReminder = ({DateTime at, List<String> names});

/// The notifications to set up now, so they also arrive while the app is closed: the morning after each planned day.
/// Repeated after every change, so what was done, skipped or moved is never announced.
final class MissedRemindersUseCase {
  const MissedRemindersUseCase();

  static const hour = 9;
  static const daysAhead = 14;

  List<MissedReminder> call(Schedule s, {DateTime? now}) {
    final at = now ?? DateTime.now(), today = at.dateOnly;
    final byDay = <DateTime, List<String>>{};
    for (final p in s.upcoming(today.addDays(-1), today.addDays(daysAhead - 1), today: today)) {
      (byDay[p.day] ??= []).add(p.name);
    }
    return [
      for (final MapEntry(key: day, value: names) in byDay.entries)
        if (DateTime(day.year, day.month, day.day + 1, hour) case final t when t.isAfter(at)) (at: t, names: names),
    ];
  }
}
