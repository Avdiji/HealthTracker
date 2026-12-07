import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/assistant/state/assistant_connection_provider.dart';
import '../../core/foods/domain/food_entity.dart';
import '../../core/foods/state/food_search_provider.dart';
import '../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../core/settings/state/settings_provider.dart';
import '../common/widgets/widgets.dart';
import '../dishes/dish_editor_screen.dart';
import '../dishes/food_editor_screen.dart';
import '../food_scan/barcode_scan_screen.dart';
import '../food_scan/photo_capture_screen.dart';
import 'portion_screen.dart';
import 'quick_add_screen.dart';

/// Search foods and dishes, or add by barcode, photo (Claude) or quick add.
class AddFoodScreen extends ConsumerStatefulWidget {
  const AddFoodScreen({super.key, required this.meal, required this.day});
  final Meal meal;
  final DateTime day;

  @override
  ConsumerState<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends ConsumerState<AddFoodScreen> {
  final _q = TextEditingController();
  late Meal _meal = widget.meal;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _open(Widget screen) async {
    final added = await Routes.push<bool>(context, screen);
    if (added == true && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final u = ref.watch(unitsProvider);
    final search = ref.watch(foodSearchProvider);
    final results = ref.watch(foodSearchResultsProvider);
    final claude = ref.watch(assistantAvailableProvider);
    return CalmScaffold(
      top: TopRow(
        left: const CloseLink(),
        center: GestureDetector(
          onTap: () async {
            final m = await pickOne<Meal>(
              context,
              title: 'Add to',
              values: Meal.values,
              label: (m) => m.label,
              selected: _meal,
            );
            if (m != null) setState(() => _meal = m);
          },
          child: Text('Add to ${_meal.label.toLowerCase()} ▾', style: AppText.body(c).copyWith(fontSize: 14)),
        ),
        right: const SizedBox(width: 12),
      ),
      bottom: Container(
        padding: const EdgeInsets.only(top: 14),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: c.line)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _Act('▥', 'Barcode', () => _open(BarcodeScanScreen(logTo: (_meal, widget.day)))),
            if (claude) _Act('◎', 'Photo → Claude', () => _open(PhotoCaptureScreen(meal: _meal, day: widget.day))),
            _Act('＋', 'Quick add', () => _open(QuickAddScreen(meal: _meal, day: widget.day))),
          ],
        ),
      ),
      children: [
        SearchInput(
          controller: _q,
          hint: 'Search foods and dishes',
          autofocus: false,
          onChanged: (v) {
            ref.read(foodSearchProvider.notifier).setQuery(v);
            setState(() {});
          },
        ),
        Padding(
          padding: const EdgeInsets.only(top: 18),
          child: Seg<SearchTab>(
            values: SearchTab.values,
            selected: search.tab,
            label: (t) => switch (t) {
              SearchTab.all => 'All',
              SearchTab.recent => 'Recent',
              SearchTab.foods => 'Foods',
              SearchTab.dishes => 'Dishes',
            },
            onChanged: ref.read(foodSearchProvider.notifier).setTab,
          ),
        ),
        AsyncView(
          results,
          builder: (hits) => Hairlines(
            top: 12,
            children: [
              for (final h in hits)
                if (h.food != null)
                  ListRow(
                    title: h.food!.name,
                    subtitle: [
                      h.food!.servings.isEmpty ? '100 g' : h.food!.servings.first.label,
                      if (h.food!.brand.isNotEmpty) h.food!.brand,
                      if (h.food!.source == FoodSource.off) 'Open Food Facts',
                      if (h.food!.source == FoodSource.claude) 'from Claude',
                    ].join(' · '),
                    trailingText: u.fmtEnergy(h.food!.forGrams(h.food!.defaultGrams).kcal),
                    onTap: () => _open(PortionScreen.food(food: h.food!, meal: _meal, day: widget.day)),
                  )
                else
                  ListRow(
                    title: h.dish!.name,
                    subtitle: 'dish · 1 serving${h.dish!.favorite ? ' · ★' : ''}',
                    trailingText: u.fmtEnergy(h.dish!.perServing.kcal),
                    onTap: () => _open(PortionScreen.dish(dish: h.dish!, meal: _meal, day: widget.day)),
                  ),
              ListRow(
                title: '',
                titleWidget: Text(
                  _q.text.trim().isEmpty ? '＋ Create food' : '＋ Create food “${_q.text.trim()}”',
                  style: TextStyle(color: c.accent, fontSize: 15),
                ),
                onTap: () => _open(FoodEditorScreen(initialName: _q.text.trim(), logTo: (_meal, widget.day))),
              ),
              ListRow(
                title: '',
                titleWidget: Text('＋ Create dish', style: TextStyle(color: c.accent, fontSize: 15)),
                onTap: () => Routes.push<void>(context, DishEditorScreen(initialName: _q.text.trim())),
              ),
            ],
          ),
        ),
        if (results.value?.isEmpty ?? false)
          const EmptyState('No match. Try another word, scan the barcode or create the food.', top: 12),
      ],
    );
  }
}

class _Act extends StatelessWidget {
  const _Act(this.symbol, this.label, this.onTap);
  final String symbol;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Column(
      children: [
        StepButton(symbol, onTap: onTap, color: context.c.accent),
        const SizedBox(height: 6),
        Text(label, style: TextStyle(fontSize: 13, color: context.c.text)),
      ],
    ),
  );
}
