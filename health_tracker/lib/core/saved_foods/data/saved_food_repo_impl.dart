import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/db/app_database.dart';
import '../../../utils/extensions/object_ext.dart';
import '../../nutrition/domain/macros.dart';
import '../domain/saved_food_entity.dart';
import '../domain/saved_food_repo.dart';

final class SavedFoodRepoImpl implements SavedFoodRepo {
  const SavedFoodRepoImpl(this._db);
  final AppDatabase _db;

  static SavedFood toEntity(SavedFoodRow r) => SavedFood(
    id: r.id,
    name: r.name,
    grams: r.grams,
    macros: Macros(kcal: r.kcal, protein: r.protein, carbs: r.carbs, fat: r.fat),
    note: r.note,
    barcode: r.barcode,
    source: SavedFoodSource.values.asNameMap()[r.source] ?? SavedFoodSource.manual,
    favorite: r.favorite,
    lastUsedAt: r.lastUsedAt,
  );

  static SavedFoodsCompanion toCompanion(SavedFood s) => SavedFoodsCompanion(
    name: Value(s.name),
    grams: Value(s.grams),
    kcal: Value(s.macros.kcal),
    protein: Value(s.macros.protein),
    carbs: Value(s.macros.carbs),
    fat: Value(s.macros.fat),
    note: Value(s.note),
    barcode: Value(s.barcode),
    source: Value(s.source.name),
    favorite: Value(s.favorite),
  );

  SimpleSelectStatement<$SavedFoodsTable, SavedFoodRow> get _all => _db.select(_db.savedFoods)
    ..orderBy([
      (t) => OrderingTerm.desc(t.favorite),
      (t) => OrderingTerm(expression: t.lastUsedAt, mode: OrderingMode.desc, nulls: NullsOrder.last),
      (t) => OrderingTerm.asc(t.name),
    ]);

  @override
  Stream<List<SavedFood>> watchAll() => _all.watch().map((r) => r.map(toEntity).toList());

  @override
  Future<List<SavedFood>> getAll() async => (await _all.get()).map(toEntity).toList();

  @override
  Future<SavedFood?> byBarcode(String barcode) async =>
      (await (_db.select(_db.savedFoods)
                ..where((t) => t.barcode.equals(barcode))
                ..limit(1))
              .getSingleOrNull())
          ?.let(toEntity);

  @override
  Future<int> save(SavedFood item) async {
    if (item.id == null) return _db.into(_db.savedFoods).insert(toCompanion(item));
    await (_db.update(_db.savedFoods)..where((t) => t.id.equals(item.id!))).write(toCompanion(item));
    return item.id!;
  }

  @override
  Future<void> delete(int id) => (_db.delete(_db.savedFoods)..where((t) => t.id.equals(id))).go();

  @override
  Future<void> markUsed(int id) => (_db.update(
    _db.savedFoods,
  )..where((t) => t.id.equals(id))).write(SavedFoodsCompanion(lastUsedAt: Value(DateTime.now())));
}

final savedFoodRepoProvider = Provider<SavedFoodRepo>((ref) => SavedFoodRepoImpl(ref.watch(appDatabaseProvider)));
