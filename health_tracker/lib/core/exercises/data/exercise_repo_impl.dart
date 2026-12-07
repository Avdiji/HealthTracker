import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/db/app_database.dart';
import '../../../utils/extensions/object_ext.dart';
import '../domain/exercise_entity.dart';
import '../domain/exercise_repo.dart';

final class ExerciseRepoImpl implements ExerciseRepo {
  const ExerciseRepoImpl(this._db);
  final AppDatabase _db;

  static Exercise toEntity(ExerciseRow r) => Exercise(
    id: r.id,
    name: r.name,
    muscleGroups: r.muscleGroups.isEmpty ? const [] : r.muscleGroups.split(',').map((s) => s.trim()).toList(),
    equipment: r.equipment,
    category: ExerciseCategory.values.asNameMap()[r.category] ?? ExerciseCategory.other,
    trackingType: TrackingType.values.asNameMap()[r.trackingType] ?? TrackingType.repsWeight,
    unit: r.unit,
    notes: r.notes,
    source: r.source,
  );

  static ExercisesCompanion toCompanion(Exercise e) => ExercisesCompanion(
    name: Value(e.name),
    muscleGroups: Value(e.muscleGroups.join(', ')),
    equipment: Value(e.equipment),
    category: Value(e.category.name),
    trackingType: Value(e.trackingType.name),
    unit: Value(e.unit),
    notes: Value(e.notes),
    source: Value(e.source),
  );

  SimpleSelectStatement<$ExercisesTable, ExerciseRow> get _ordered =>
      _db.select(_db.exercises)..orderBy([(t) => OrderingTerm.asc(t.name.lower())]);

  @override
  Stream<List<Exercise>> watchAll() => _ordered.watch().map((r) => r.map(toEntity).toList());

  @override
  Future<List<Exercise>> getAll() async => (await _ordered.get()).map(toEntity).toList();

  @override
  Future<Exercise?> byId(int id) async =>
      (await (_db.select(_db.exercises)..where((t) => t.id.equals(id))).getSingleOrNull())?.let(toEntity);

  @override
  Future<Exercise?> byName(String name) async =>
      (await (_db.select(_db.exercises)
                ..where((t) => t.name.lower().equals(name.trim().toLowerCase()))
                ..limit(1))
              .getSingleOrNull())
          ?.let(toEntity);

  @override
  Future<int> save(Exercise e) async {
    if (e.id == null) return _db.into(_db.exercises).insert(toCompanion(e));
    await (_db.update(_db.exercises)..where((t) => t.id.equals(e.id!))).write(toCompanion(e));
    return e.id!;
  }

  @override
  Future<void> delete(int id) => (_db.delete(_db.exercises)..where((t) => t.id.equals(id))).go();

  @override
  Future<int> count() async {
    final c = _db.exercises.id.count();
    return (await (_db.selectOnly(_db.exercises)..addColumns([c])).getSingle()).read(c) ?? 0;
  }
}

final exerciseRepoProvider = Provider<ExerciseRepo>((ref) => ExerciseRepoImpl(ref.watch(appDatabaseProvider)));
