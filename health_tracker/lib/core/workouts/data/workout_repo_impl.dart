import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/db/app_database.dart';
import '../../exercises/data/exercise_repo_impl.dart';
import '../../schedule/data/schedule_repo_impl.dart';
import '../domain/workout_entity.dart';
import '../domain/workout_exercise_entity.dart';
import '../domain/workout_repo.dart';

final class WorkoutRepoImpl implements WorkoutRepo {
  const WorkoutRepoImpl(this._db);
  final AppDatabase _db;

  Future<List<Workout>> _load(List<WorkoutRow> rows) async {
    if (rows.isEmpty) return [];
    final q =
        _db.select(_db.workoutExercises).join([
            innerJoin(_db.exercises, _db.exercises.id.equalsExp(_db.workoutExercises.exerciseId)),
          ])
          ..where(_db.workoutExercises.workoutId.isIn(rows.map((r) => r.id)))
          ..orderBy([OrderingTerm.asc(_db.workoutExercises.position)]);
    final byWorkout = <int, List<WorkoutExercise>>{};
    for (final r in await q.get()) {
      final we = r.readTable(_db.workoutExercises);
      (byWorkout[we.workoutId] ??= []).add(
        WorkoutExercise(
          exercise: ExerciseRepoImpl.toEntity(r.readTable(_db.exercises)),
          targetSets: we.targetSets,
          targetReps: we.targetReps,
          targetWeight: we.targetWeight,
          targetDurationSec: we.targetDurationSec,
          targetDistance: we.targetDistance,
          targetsChangedAt: we.targetsChangedAt,
        ),
      );
    }
    return [
      for (final r in rows)
        Workout(id: r.id, name: r.name, notes: r.notes, source: r.source, exercises: byWorkout[r.id] ?? const []),
    ];
  }

  @override
  Stream<List<Workout>> watchAll() => _db.watchOn([_db.workouts, _db.workoutExercises, _db.exercises], getAll);

  @override
  Future<List<Workout>> getAll() async =>
      _load(await (_db.select(_db.workouts)..orderBy([(t) => OrderingTerm.asc(t.name.lower())])).get());

  @override
  Future<Workout?> byId(int id) async {
    final l = await _load(await (_db.select(_db.workouts)..where((t) => t.id.equals(id))).get());
    return l.isEmpty ? null : l.first;
  }

  @override
  Future<Workout?> byName(String name) async {
    final l = await _load(
      await (_db.select(_db.workouts)
            ..where((t) => t.name.lower().equals(name.trim().toLowerCase()))
            ..limit(1))
          .get(),
    );
    return l.isEmpty ? null : l.first;
  }

  @override
  Future<int> save(Workout w) => _db.transaction(() async {
    final comp = WorkoutsCompanion(name: Value(w.name), notes: Value(w.notes), source: Value(w.source));
    final before = w.id == null ? <WorkoutExercise>[] : [...?(await byId(w.id!))?.exercises];
    final id = w.id ?? await _db.into(_db.workouts).insert(comp);
    if (w.id != null) {
      await (_db.update(_db.workouts)..where((t) => t.id.equals(id))).write(comp);
      await (_db.delete(_db.workoutExercises)..where((t) => t.workoutId.equals(id))).go();
    }
    var pos = 0;
    for (final e in w.exercises) {
      final i = before.indexWhere((b) => b.exercise.id == e.exercise.id);
      final old = i < 0 ? null : before.removeAt(i);
      await _db
          .into(_db.workoutExercises)
          .insert(
            WorkoutExercisesCompanion.insert(
              workoutId: id,
              exerciseId: e.exercise.id!,
              position: pos++,
              targetSets: Value(e.targetSets),
              targetReps: Value(e.targetReps),
              targetWeight: Value(e.targetWeight),
              targetDurationSec: Value(e.targetDurationSec),
              targetDistance: Value(e.targetDistance),
              targetsChangedAt: Value(old == null || old.sameTargets(e) ? old?.targetsChangedAt : DateTime.now()),
            ),
          );
    }
    return id;
  });

  @override
  Future<void> delete(int id) => _db.transaction(() async {
    // Out of the order first, so the order keeps its place.
    await ScheduleRepoImpl(_db).savePlan(id, null);
    await (_db.delete(_db.workouts)..where((t) => t.id.equals(id))).go();
  });
}

final workoutRepoProvider = Provider<WorkoutRepo>((ref) => WorkoutRepoImpl(ref.watch(appDatabaseProvider)));
