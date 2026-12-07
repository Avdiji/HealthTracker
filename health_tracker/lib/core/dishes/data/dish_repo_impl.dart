import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/db/app_database.dart';
import '../../foods/data/food_repo_impl.dart';
import '../domain/dish_entity.dart';
import '../domain/dish_ingredient_entity.dart';
import '../domain/dish_repo.dart';

final class DishRepoImpl implements DishRepo {
  const DishRepoImpl(this._db);
  final AppDatabase _db;

  Future<List<Dish>> _load(List<DishRow> rows) async {
    if (rows.isEmpty) return [];
    final ids = rows.map((r) => r.id).toList();
    final q =
        _db.select(_db.dishIngredients).join([innerJoin(_db.foods, _db.foods.id.equalsExp(_db.dishIngredients.foodId))])
          ..where(_db.dishIngredients.dishId.isIn(ids))
          ..orderBy([OrderingTerm.asc(_db.dishIngredients.position)]);
    final byDish = <int, List<DishIngredient>>{};
    for (final r in await q.get()) {
      final ing = r.readTable(_db.dishIngredients);
      (byDish[ing.dishId] ??= []).add(
        DishIngredient(food: FoodRepoImpl.toEntity(r.readTable(_db.foods)), grams: ing.grams),
      );
    }
    return [
      for (final r in rows)
        Dish(
          id: r.id,
          name: r.name,
          servings: r.servings,
          favorite: r.favorite,
          notes: r.notes,
          source: r.source,
          ingredients: byDish[r.id] ?? const [],
        ),
    ];
  }

  SimpleSelectStatement<$DishesTable, DishRow> get _ordered =>
      _db.select(_db.dishes)..orderBy([(t) => OrderingTerm.desc(t.favorite), (t) => OrderingTerm.asc(t.name)]);

  @override
  Stream<List<Dish>> watchAll() => _db.watchOn([_db.dishes, _db.dishIngredients, _db.foods], getAll);

  @override
  Stream<Dish?> watchById(int id) => watchAll().map((all) {
    for (final d in all) {
      if (d.id == id) return d;
    }
    return null;
  });

  @override
  Stream<int> watchCount() {
    final c = _db.dishes.id.count();
    return (_db.selectOnly(_db.dishes)..addColumns([c])).watchSingle().map((r) => r.read(c) ?? 0);
  }

  @override
  Future<List<Dish>> getAll() async => _load(await _ordered.get());

  @override
  Future<List<Dish>> search(String query) async {
    final q = '%${query.toLowerCase()}%';
    return _load(await (_db.select(_db.dishes)..where((t) => t.name.lower().like(q))).get());
  }

  @override
  Future<Dish?> byId(int id) async {
    final rows = await (_db.select(_db.dishes)..where((t) => t.id.equals(id))).get();
    final all = await _load(rows);
    return all.isEmpty ? null : all.first;
  }

  @override
  Future<int> save(Dish dish) => _db.transaction(() async {
    final comp = DishesCompanion(
      name: Value(dish.name),
      servings: Value(dish.servings),
      favorite: Value(dish.favorite),
      notes: Value(dish.notes),
      source: Value(dish.source),
    );
    final id = dish.id ?? await _db.into(_db.dishes).insert(comp);
    if (dish.id != null) {
      await (_db.update(_db.dishes)..where((t) => t.id.equals(id))).write(comp);
      await (_db.delete(_db.dishIngredients)..where((t) => t.dishId.equals(id))).go();
    }
    var pos = 0;
    for (final i in dish.ingredients) {
      await _db
          .into(_db.dishIngredients)
          .insert(DishIngredientsCompanion.insert(dishId: id, foodId: i.food.id!, grams: i.grams, position: pos++));
    }
    return id;
  });

  @override
  Future<void> delete(int id) => (_db.delete(_db.dishes)..where((t) => t.id.equals(id))).go();

  @override
  Future<void> markUsed(int id) =>
      (_db.update(_db.dishes)..where((t) => t.id.equals(id))).write(DishesCompanion(lastUsedAt: Value(DateTime.now())));
}

final dishRepoProvider = Provider<DishRepo>((ref) => DishRepoImpl(ref.watch(appDatabaseProvider)));
