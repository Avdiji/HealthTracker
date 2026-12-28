import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/db/app_database.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../../utils/extensions/object_ext.dart';
import '../domain/body_entry_entity.dart';
import '../domain/body_repo.dart';

final class BodyRepoImpl implements BodyRepo {
  const BodyRepoImpl(this._db);
  final AppDatabase _db;

  static BodyEntry toEntity(BodyEntryRow r) => BodyEntry(
    id: r.id,
    day: Days.parse(r.day),
    weight: r.weight,
    waist: r.waist,
    chest: r.chest,
    arm: r.arm,
    hips: r.hips,
    note: r.note,
    source: r.source,
  );

  @override
  Stream<List<BodyEntry>> watchAll() => (_db.select(
    _db.bodyEntries,
  )..orderBy([(t) => OrderingTerm.asc(t.day)])).watch().map((r) => r.map(toEntity).toList());

  @override
  Future<List<BodyEntry>> getRange(DateTime from, DateTime to) async =>
      (await (_db.select(_db.bodyEntries)
                ..where((t) => t.day.isBetweenValues(from.dayKey, to.dayKey))
                ..orderBy([(t) => OrderingTerm.asc(t.day)]))
              .get())
          .map(toEntity)
          .toList();

  @override
  Future<BodyEntry?> byId(int id) async =>
      (await (_db.select(_db.bodyEntries)..where((t) => t.id.equals(id))).getSingleOrNull())?.let(toEntity);

  @override
  Future<BodyEntry?> latestWeight() async =>
      (await (_db.select(_db.bodyEntries)
                ..where((t) => t.weight.isNotNull())
                ..orderBy([(t) => OrderingTerm.desc(t.day)])
                ..limit(1))
              .getSingleOrNull())
          ?.let(toEntity);

  @override
  Future<void> upsert(BodyEntry e) async {
    final existing = await (_db.select(_db.bodyEntries)..where((t) => t.day.equals(e.day.dayKey))).getSingleOrNull();
    final comp = BodyEntriesCompanion(
      day: Value(e.day.dayKey),
      weight: Value(e.weight ?? existing?.weight),
      waist: Value(e.waist ?? existing?.waist),
      chest: Value(e.chest ?? existing?.chest),
      arm: Value(e.arm ?? existing?.arm),
      hips: Value(e.hips ?? existing?.hips),
      note: Value(e.note.isEmpty ? existing?.note ?? '' : e.note),
      source: Value(e.source),
    );
    if (existing == null) {
      await _db.into(_db.bodyEntries).insert(comp);
    } else {
      await (_db.update(_db.bodyEntries)..where((t) => t.id.equals(existing.id))).write(comp);
    }
  }

  @override
  Future<void> update(BodyEntry e) => (_db.update(_db.bodyEntries)..where((t) => t.id.equals(e.id!))).write(
    BodyEntriesCompanion(
      weight: Value(e.weight),
      waist: Value(e.waist),
      chest: Value(e.chest),
      arm: Value(e.arm),
      hips: Value(e.hips),
      note: Value(e.note),
    ),
  );

  @override
  Future<void> delete(int id) => (_db.delete(_db.bodyEntries)..where((t) => t.id.equals(id))).go();
}

final bodyRepoProvider = Provider<BodyRepo>((ref) => BodyRepoImpl(ref.watch(appDatabaseProvider)));
