import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../dishes/data/dish_repo_impl.dart';
import '../../dishes/domain/dish_entity.dart';
import '../data/food_repo_impl.dart';
import '../domain/food_entity.dart';
import '../domain/food_usecases.dart';

enum SearchTab { all, recent, foods, dishes }

/// One search hit: a food or a dish.
final class FoodHit {
  const FoodHit.food(Food this.food) : dish = null;
  const FoodHit.dish(Dish this.dish) : food = null;
  final Food? food;
  final Dish? dish;
}

final class FoodSearchState {
  const FoodSearchState({this.query = '', this.tab = SearchTab.all});
  final String query;
  final SearchTab tab;
}

final class FoodSearchNotifier extends Notifier<FoodSearchState> {
  @override
  FoodSearchState build() => const FoodSearchState();

  void setQuery(String q) => state = FoodSearchState(query: q, tab: state.tab);
  void setTab(SearchTab t) => state = FoodSearchState(query: state.query, tab: t);
}

final foodSearchProvider = NotifierProvider.autoDispose<FoodSearchNotifier, FoodSearchState>(FoodSearchNotifier.new);

final foodSearchResultsProvider = FutureProvider.autoDispose<List<FoodHit>>((ref) async {
  final s = ref.watch(foodSearchProvider);
  ref.watch(foodsProvider); // refresh after changes
  ref.watch(dishesListProvider);
  final foods = ref.watch(foodRepoProvider);
  final dishes = ref.watch(dishRepoProvider);
  final q = s.query.trim();

  Future<List<Food>> foodHits() => q.isEmpty ? foods.recent(limit: 40) : foods.search(q);
  Future<List<Dish>> dishHits() => q.isEmpty ? dishes.getAll() : dishes.search(q);

  switch (s.tab) {
    case SearchTab.recent:
      final recent = await foods.recent(limit: 40);
      return recent
          .where((f) => f.lastUsedAt != null && (q.isEmpty || f.name.toLowerCase().contains(q.toLowerCase())))
          .map(FoodHit.food)
          .toList();
    case SearchTab.foods:
      return (await foodHits()).map(FoodHit.food).toList();
    case SearchTab.dishes:
      return (await dishHits()).map(FoodHit.dish).toList();
    case SearchTab.all:
      final hits = [...(await foodHits()).map(FoodHit.food), ...(await dishHits()).map(FoodHit.dish)];
      if (q.isEmpty) return hits;
      // Names that start with the query first, then the rest, keeping the repo order inside each group.
      final lq = q.toLowerCase();
      bool starts(FoodHit h) => (h.food?.name ?? h.dish!.name).toLowerCase().startsWith(lq);
      return [...hits.where(starts), ...hits.where((h) => !starts(h))];
  }
});

final foodsProvider = StreamProvider<List<Food>>((ref) => ref.watch(foodRepoProvider).watchAll());
final foodCountProvider = StreamProvider<int>((ref) => ref.watch(foodRepoProvider).watchCount());
final dishesListProvider = StreamProvider<List<Dish>>((ref) => ref.watch(dishRepoProvider).watchAll());

final saveFoodProvider = Provider((ref) => SaveFoodUseCase(ref.watch(foodRepoProvider)));
final deleteFoodProvider = Provider((ref) => DeleteFoodUseCase(ref.watch(foodRepoProvider)));
