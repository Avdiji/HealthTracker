import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/db/app_database.dart';
import '../../../utils/extensions/date_ext.dart';
import '../domain/schedule_entity.dart';
import '../domain/schedule_repo.dart';
import '../domain/workout_plan_entity.dart';

final class ScheduleRepoImpl implements ScheduleRepo {
  const ScheduleRepoImpl(this._db);
  final AppDatabase _db;

  @override
  Stream<Schedule> watch() =>
      _db.watchOn([_db.workoutPlans, _db.planChanges, _db.orderSlots, _db.workouts, _db.sessions], get);

  @override
  Future<Schedule> get() async {
    final plans = await _db.select(_db.workoutPlans).get();
    final slots = await (_db.select(_db.orderSlots)..orderBy([(t) => OrderingTerm.asc(t.position)])).get();
    if (plans.isEmpty && slots.isEmpty) return const Schedule();
    final names = {for (final w in await _db.select(_db.workouts).get()) w.id: w.name};
    final changes = await _db.select(_db.planChanges).get();
    final order = _order(slots, names);
    final today = Days.today;
    return Schedule(
      names: names,
      plans: {for (final p in plans) p.workoutId: _plan(p)},
      changes: [
        for (final c in changes)
          PlanChange(
            workoutId: c.workoutId,
            day: Days.parse(c.day),
            movedTo: c.movedTo == null ? null : Days.parse(c.movedTo!),
          ),
      ],
      order: order,
      done: await _done(
        // As far back as an open plan can reach.
        [?order?.nextDay, today.addDays(-2 * IntervalPlan.maxDays)].reduce((a, b) => a.isBefore(b) ? a : b),
      ),
    );
  }

  static WorkoutPlan _plan(WorkoutPlanRow r) => r.type == 'interval'
      ? IntervalPlan(every: r.everyDays < 1 ? 1 : r.everyDays, start: Days.parse(r.startDay))
      : WeekdaysPlan(days: r.weekdays.split(',').map(int.tryParse).nonNulls.toSet(), since: Days.parse(r.startDay));

  static WorkoutOrder? _order(List<OrderSlotRow> rows, Map<int, String> names) {
    if (!rows.any((r) => r.workoutId != null)) return null;
    final next = rows.indexWhere((r) => r.dueDay != null);
    return WorkoutOrder(
      slots: [
        for (final r in rows)
          if (r.workoutId == null)
            const OrderSlot.rest()
          else
            OrderSlot(workoutId: r.workoutId, name: names[r.workoutId] ?? ''),
      ],
      next: next < 0 ? 0 : next,
      nextDay: next < 0 ? Days.today : Days.parse(rows[next].dueDay!),
    );
  }

  /// Days on which saved workouts were finished, without loading their sets.
  Future<Map<int, List<DateTime>>> _done(DateTime from) async {
    final s = _db.sessions;
    final q = _db.selectOnly(s)
      ..addColumns([s.workoutId, s.startedAt])
      ..where(s.workoutId.isNotNull() & s.endedAt.isNotNull() & s.startedAt.isBiggerOrEqualValue(from))
      ..orderBy([OrderingTerm.asc(s.startedAt)]);
    final out = <int, List<DateTime>>{};
    for (final r in await q.get()) {
      (out[r.read<int>(s.workoutId)!] ??= []).add(r.read(s.startedAt)!.dateOnly);
    }
    return out;
  }

  @override
  Future<void> savePlan(int workoutId, WorkoutPlan? plan) => _db.transaction(() async {
    if (plan is! WorkoutOrder) {
      final order = (await get()).currentOrder(Days.today);
      if (order != null && order.contains(workoutId)) await saveOrder(order.without(workoutId));
    }
    await _clear([workoutId]);
    switch (plan) {
      case WorkoutOrder():
        await saveOrder(plan);
      case WeekdaysPlan():
        await _db
            .into(_db.workoutPlans)
            .insert(
              WorkoutPlansCompanion.insert(
                workoutId: workoutId,
                type: 'weekdays',
                weekdays: Value(plan.sorted.join(',')),
                startDay: plan.since.dayKey,
              ),
            );
      case IntervalPlan():
        await _db
            .into(_db.workoutPlans)
            .insert(
              WorkoutPlansCompanion.insert(
                workoutId: workoutId,
                type: 'interval',
                everyDays: Value(plan.every),
                startDay: plan.start.dayKey,
              ),
            );
      case null:
    }
  });

  /// Removes the own plans of [workoutIds], with what was skipped and moved.
  Future<void> _clear(Iterable<int> workoutIds) async {
    await (_db.delete(_db.workoutPlans)..where((t) => t.workoutId.isIn(workoutIds))).go();
    await (_db.delete(_db.planChanges)..where((t) => t.workoutId.isIn(workoutIds))).go();
  }

  @override
  Future<void> saveOrder(WorkoutOrder? order) => _db.transaction(() async {
    await _db.delete(_db.orderSlots).go();
    if (order == null || !order.hasWorkout) return;
    await _clear({for (final s in order.slots) ?s.workoutId});
    for (final (i, s) in order.slots.indexed) {
      await _db
          .into(_db.orderSlots)
          .insert(
            OrderSlotsCompanion.insert(
              position: i,
              workoutId: Value(s.workoutId),
              dueDay: Value(i == order.next ? order.nextDay.dayKey : null),
            ),
          );
    }
  });

  @override
  Future<void> saveChange(PlanChange c) => _db.transaction(() async {
    // Old ones no longer matter: only the latest planned day of a workout can be open.
    final old = Days.today.addDays(-3 * IntervalPlan.maxDays).dayKey;
    await (_db.delete(_db.planChanges)..where((t) => t.day.isSmallerThanValue(old))).go();
    await (_db.delete(
      _db.planChanges,
    )..where((t) => t.workoutId.equals(c.workoutId) & t.day.equals(c.day.dayKey))).go();
    await _db
        .into(_db.planChanges)
        .insert(
          PlanChangesCompanion.insert(workoutId: c.workoutId, day: c.day.dayKey, movedTo: Value(c.movedTo?.dayKey)),
        );
  });
}

final scheduleRepoProvider = Provider<ScheduleRepo>((ref) => ScheduleRepoImpl(ref.watch(appDatabaseProvider)));
