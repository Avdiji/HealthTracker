import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/dishes/domain/dish_entity.dart';
import '../../core/foods/domain/food_entity.dart';
import '../../core/foods/state/food_search_provider.dart';
import '../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../utils/extensions/date_ext.dart';
import '../../utils/formatters/units.dart';
import '../common/widgets/widgets.dart';
import '../food_scan/barcode_scan_screen.dart';
import '../nutrition/portion_screen.dart';
import 'dish_editor_screen.dart';
import 'food_editor_screen.dart';

enum _Tab { dishes, foods }

enum _New { dish, food, barcode }

/// My dishes and my foods (F-NU-07 / F-NU-08). Creating something here never logs it;
/// "Log" on a row adds it to today.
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

  Future<void> _new() async {
    final a = await pickOne<_New>(
      context,
      title: 'New',
      values: _New.values,
      label: (a) => switch (a) {
        _New.dish => 'Dish · from your foods',
        _New.food => 'Food · enter values',
        _New.barcode => 'Food · scan barcode',
      },
    );
    if (!mounted || a == null) return;
    final name = _q.text.trim();
    await Routes.push<void>(context, switch (a) {
      _New.dish => DishEditorScreen(initialName: name),
      _New.food => FoodEditorScreen(initialName: name),
      _New.barcode => const BarcodeScanScreen(),
    });
  }

  /// Opens the portion picker for today, at the meal that fits the current time.
  Future<void> _log(Widget Function(Meal meal, DateTime day) portion) async {
    final added = await Routes.push<bool>(context, portion(Meal.forTime(DateTime.now()), Days.today));
    if (added == true && mounted) context.toast('Added to today');
  }

  @override
  Widget build(BuildContext context) {
    final u = ref.watch(unitsProvider);
    final q = _q.text.trim().toLowerCase();
    return CalmScaffold(
      top: TopRow(
        left: const BackLink('Food'),
        right: TextLink('＋ New', size: 13, onTap: _new),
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
              if (list.isEmpty) return const EmptyState('No foods yet. Add one with ＋ New or scan a barcode.');
              return Hairlines(top: 12, children: [for (final f in list.take(200)) _foodRow(f, u)]);
            },
          ),
      ],
    );
  }

  Widget _logLink(VoidCallback onTap) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.only(left: 16),
      child: Text('Log', style: AppText.link(context.c).copyWith(fontSize: 13)),
    ),
  );

  Widget _dishRow(Dish d, Units u) => ListRow(
    title: '${d.favorite ? '★ ' : ''}${d.name}',
    subtitle:
        '${u.fmtEnergy(d.perServing.kcal)} ${u.e} · ${d.servings.round()} servings · '
        '${macroLine(d.perServing.protein, d.perServing.carbs)}',
    onTap: () => Routes.push(context, DishEditorScreen(dish: d)),
    trailing: _logLink(() => _log((meal, day) => PortionScreen.dish(dish: d, meal: meal, day: day))),
  );

  Widget _foodRow(Food f, Units u) => ListRow(
    title: f.displayName,
    subtitle: [
      '${u.fmtEnergy(f.kcal100)} ${u.e} / 100 g · ${macroLine(f.protein100, f.carbs100)}',
      if (f.source == FoodSource.off) 'Open Food Facts',
      if (f.source == FoodSource.claude) 'from Claude',
    ].join(' · '),
    onTap: () => Routes.push(context, FoodEditorScreen(food: f)),
    trailing: _logLink(() => _log((meal, day) => PortionScreen.food(food: f, meal: meal, day: day))),
  );
}
