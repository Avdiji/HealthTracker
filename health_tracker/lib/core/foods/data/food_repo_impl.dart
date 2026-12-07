import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/db/app_database.dart';
import '../../../utils/extensions/object_ext.dart';
import '../domain/food_entity.dart';
import '../domain/food_repo.dart';

final class FoodRepoImpl implements FoodRepo {
  const FoodRepoImpl(this._db);
  final AppDatabase _db;

  static Food toEntity(FoodRow r) => Food(
    id: r.id,
    name: r.name,
    brand: r.brand,
    kcal100: r.kcal100,
    protein100: r.protein100,
    carbs100: r.carbs100,
    fat100: r.fat100,
    servings: Food.decodeServings(r.servingsJson),
    barcode: r.barcode,
    source: FoodSource.values.asNameMap()[r.source] ?? FoodSource.manual,
    favorite: r.favorite,
    lastUsedAt: r.lastUsedAt,
  );

  static FoodsCompanion toCompanion(Food f) => FoodsCompanion(
    name: Value(f.name),
    brand: Value(f.brand),
    kcal100: Value(f.kcal100),
    protein100: Value(f.protein100),
    carbs100: Value(f.carbs100),
    fat100: Value(f.fat100),
    servingsJson: Value(Food.encodeServings(f.servings)),
    barcode: Value(f.barcode),
    source: Value(f.source.name),
    favorite: Value(f.favorite),
  );

  @override
  Stream<List<Food>> watchAll() =>
      (_db.select(_db.foods)..orderBy([(t) => OrderingTerm.asc(t.name)])).watch().map((r) => r.map(toEntity).toList());

  @override
  Stream<int> watchCount() {
    final c = _db.foods.id.count();
    return (_db.selectOnly(_db.foods)..addColumns([c])).watchSingle().map((r) => r.read(c) ?? 0);
  }

  @override
  Future<List<Food>> search(String query, {int limit = 50}) async {
    final q = '%${query.toLowerCase()}%';
    final rows =
        await (_db.select(_db.foods)
              ..where((t) => t.name.lower().like(q) | t.brand.lower().like(q) | t.barcode.equals(query))
              ..orderBy([
                (t) => OrderingTerm.desc(t.favorite),
                (t) => OrderingTerm(expression: t.lastUsedAt, mode: OrderingMode.desc, nulls: NullsOrder.last),
                (t) => OrderingTerm.asc(t.name),
              ])
              ..limit(limit))
            .get();
    return rows.map(toEntity).toList();
  }

  @override
  Future<List<Food>> recent({int limit = 30}) async {
    final rows =
        await (_db.select(_db.foods)
              ..orderBy([
                (t) => OrderingTerm(expression: t.lastUsedAt, mode: OrderingMode.desc, nulls: NullsOrder.last),
                (t) => OrderingTerm.asc(t.name),
              ])
              ..limit(limit))
            .get();
    return rows.map(toEntity).toList();
  }

  @override
  Future<Food?> byId(int id) async =>
      (await (_db.select(_db.foods)..where((t) => t.id.equals(id))).getSingleOrNull())?.let(toEntity);

  @override
  Future<Food?> byBarcode(String barcode) async =>
      (await (_db.select(_db.foods)
                ..where((t) => t.barcode.equals(barcode))
                ..limit(1))
              .getSingleOrNull())
          ?.let(toEntity);

  @override
  Future<Food?> byName(String name) async =>
      (await (_db.select(_db.foods)
                ..where((t) => t.name.lower().equals(name.trim().toLowerCase()))
                ..limit(1))
              .getSingleOrNull())
          ?.let(toEntity);

  @override
  Future<int> save(Food food) async {
    if (food.id == null) return _db.into(_db.foods).insert(toCompanion(food));
    await (_db.update(_db.foods)..where((t) => t.id.equals(food.id!))).write(toCompanion(food));
    return food.id!;
  }

  @override
  Future<void> delete(int id) => (_db.delete(_db.foods)..where((t) => t.id.equals(id))).go();

  @override
  Future<void> markUsed(int id) => (_db.update(
    _db.foods,
  )..where((t) => t.id.equals(id))).write(FoodsCompanion(lastUsedAt: Value(DateTime.now())));
}

final foodRepoProvider = Provider<FoodRepo>((ref) => FoodRepoImpl(ref.watch(appDatabaseProvider)));
