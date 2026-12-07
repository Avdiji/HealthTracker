import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../core/dishes/domain/dish_entity.dart';
import '../../core/foods/domain/food_entity.dart';
import '../../core/foods/state/food_search_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../utils/formatters/units.dart';
import '../common/widgets/widgets.dart';
import 'dish_editor_screen.dart';
import 'food_editor_screen.dart';

enum _Tab { dishes, foods }

/// My dishes and my foods (F-NU-07 / F-NU-08).
class DishListScreen extends ConsumerStatefulWidget {
  const DishListScreen({super.key});

  @override
  ConsumerState<DishListScreen> createState() => _DishListScreenState();
}

class _DishListScreenState extends ConsumerState<DishListScreen> {
  _Tab _tab = _Tab.dishes;
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final u = ref.watch(unitsProvider);
    final q = _q.text.trim().toLowerCase();
    return CalmScaffold(
      top: TopRow(
        left: const BackLink('Food'),
        right: TextLink(
          _tab == _Tab.dishes ? '＋ Dish' : '＋ Food',
          size: 13,
          onTap: () => Routes.push(context, _tab == _Tab.dishes ? const DishEditorScreen() : const FoodEditorScreen()),
        ),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 26),
          child: Seg<_Tab>(
            values: _Tab.values,
            selected: _tab,
            fontSize: 22,
            gap: 22,
            label: (t) => t == _Tab.dishes ? 'Dishes' : 'Foods',
            onChanged: (t) => setState(() => _tab = t),
          ),
        ),
        SearchInput(controller: _q, hint: 'Search', onChanged: (_) => setState(() {}), top: 18),
        if (_tab == _Tab.dishes)
          AsyncView(
            ref.watch(dishesListProvider),
            builder: (all) {
              final list = all.where((d) => q.isEmpty || d.name.toLowerCase().contains(q)).toList();
              if (list.isEmpty) {
                return const EmptyState('No dishes yet. Build one from your foods, e.g. your usual chili.');
              }
              return Hairlines(top: 12, children: [for (final d in list) _dishRow(d, u)]);
            },
          )
        else
          AsyncView(
            ref.watch(foodsProvider),
            builder: (all) {
              final list = all.where((f) => q.isEmpty || f.displayName.toLowerCase().contains(q)).toList();
              if (list.isEmpty) return const EmptyState('No foods match.');
              return Hairlines(top: 12, children: [for (final f in list.take(200)) _foodRow(f, u)]);
            },
          ),
      ],
    );
  }

  Widget _dishRow(Dish d, Units u) => ListRow(
    title: '${d.favorite ? '★ ' : ''}${d.name}',
    subtitle:
        '${d.ingredients.length} ingredients · ${d.servings.round()} servings · ${macroLine(d.perServing.protein, d.perServing.carbs)}',
    trailingText: u.fmtEnergy(d.perServing.kcal),
    onTap: () => Routes.push(context, DishEditorScreen(dish: d)),
  );

  Widget _foodRow(Food f, Units u) => ListRow(
    title: f.displayName,
    subtitle: [
      '100 g · ${macroLine(f.protein100, f.carbs100)}',
      if (f.source == FoodSource.off) 'Open Food Facts',
      if (f.source == FoodSource.claude) 'from Claude',
    ].join(' · '),
    trailingText: u.fmtEnergy(f.kcal100),
    onTap: () => Routes.push(context, FoodEditorScreen(food: f)),
  );
}
