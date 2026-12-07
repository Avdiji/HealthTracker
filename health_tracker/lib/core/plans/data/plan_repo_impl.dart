import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/db/app_database.dart';
import '../../workouts/data/workout_repo_impl.dart';
import '../../workouts/domain/workout_repo.dart';
import '../domain/plan_day_entity.dart';
import '../domain/plan_entity.dart';
import '../domain/plan_repo.dart';

final class PlanRepoImpl implements PlanRepo {
  const PlanRepoImpl(this._db, this._workouts);
  final AppDatabase _db;
  final WorkoutRepo _workouts;

  Future<List<Plan>> _load(List<PlanRow> rows) async {
    if (rows.isEmpty) return [];
    final workouts = {for (final w in await _workouts.getAll()) w.id!: w};
    final dayRows =
        await (_db.select(_db.planDays)
              ..where((t) => t.planId.isIn(rows.map((r) => r.id)))
              ..orderBy([(t) => OrderingTerm.asc(t.weekday), (t) => OrderingTerm.asc(t.timeOfDay)]))
            .get();
    final byPlan = <int, List<PlanDay>>{};
    for (final d in dayRows) {
      final w = workouts[d.workoutId];
      if (w == null) continue;
      (byPlan[d.planId] ??= []).add(PlanDay(weekday: d.weekday, workout: w, timeOfDay: d.timeOfDay));
    }
    return [
      for (final r in rows)
        Plan(
          id: r.id,
          name: r.name,
          goal: r.goal,
          startDate: r.startDate,
          weeks: r.weeks,
          isActive: r.isActive,
          source: r.source,
          days: byPlan[r.id] ?? const [],
        ),
    ];
  }

  List<ResultSetImplementation<dynamic, dynamic>> get _tables => [
    _db.plans,
    _db.planDays,
    _db.workouts,
    _db.workoutExercises,
    _db.exercises,
  ];

  @override
  Stream<List<Plan>> watchAll() => _db.watchOn(_tables, getAll);

  @override
  Stream<Plan?> watchActive() => _db.watchOn(_tables, getActive);

  @override
  Future<List<Plan>> getAll() async => _load(
    await (_db.select(
      _db.plans,
    )..orderBy([(t) => OrderingTerm.desc(t.isActive), (t) => OrderingTerm.desc(t.startDate)])).get(),
  );

  @override
  Future<Plan?> getActive() async {
    final l = await _load(
      await (_db.select(_db.plans)
            ..where((t) => t.isActive.equals(true))
            ..limit(1))
          .get(),
    );
    return l.isEmpty ? null : l.first;
  }

  @override
  Future<Plan?> byId(int id) async {
    final l = await _load(await (_db.select(_db.plans)..where((t) => t.id.equals(id))).get());
    return l.isEmpty ? null : l.first;
  }

  @override
  Future<int> save(Plan p) => _db.transaction(() async {
    final comp = PlansCompanion(
      name: Value(p.name),
      goal: Value(p.goal),
      startDate: Value(p.startDate),
      weeks: Value(p.weeks),
      isActive: Value(p.isActive),
      source: Value(p.source),
    );
    final id = p.id ?? await _db.into(_db.plans).insert(comp);
    if (p.id != null) {
      await (_db.update(_db.plans)..where((t) => t.id.equals(id))).write(comp);
      await (_db.delete(_db.planDays)..where((t) => t.planId.equals(id))).go();
    }
    for (final d in p.days) {
      await _db
          .into(_db.planDays)
          .insert(
            PlanDaysCompanion.insert(
              planId: id,
              weekday: d.weekday,
              workoutId: d.workout.id!,
              timeOfDay: Value(d.timeOfDay),
            ),
          );
    }
    return id;
  });

  @override
  Future<void> setActive(int? id) => _db.transaction(() async {
    await _db.update(_db.plans).write(const PlansCompanion(isActive: Value(false)));
    if (id != null) {
      await (_db.update(_db.plans)..where((t) => t.id.equals(id))).write(const PlansCompanion(isActive: Value(true)));
    }
  });

  @override
  Future<void> delete(int id) => (_db.delete(_db.plans)..where((t) => t.id.equals(id))).go();
}

final planRepoProvider = Provider<PlanRepo>(
  (ref) => PlanRepoImpl(ref.watch(appDatabaseProvider), ref.watch(workoutRepoProvider)),
);
