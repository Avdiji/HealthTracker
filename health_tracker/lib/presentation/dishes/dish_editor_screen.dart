import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/dishes/domain/dish_entity.dart';
import '../../core/dishes/state/dish_editor_provider.dart';
import '../../core/dishes/state/dish_provider.dart';
import '../../core/foods/domain/food_entity.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../../utils/extensions/num_ext.dart';
import '../../utils/formatters/units.dart';
import '../common/widgets/widgets.dart';
import 'food_picker_screen.dart';

/// Dish builder: ingredients with grams, number of servings, macros per serving (F-NU-08).
class DishEditorScreen extends ConsumerStatefulWidget {
  const DishEditorScreen({super.key, this.dish, this.initialName = ''});
  final Dish? dish;
  final String initialName;

  @override
  ConsumerState<DishEditorScreen> createState() => _DishEditorScreenState();
}

class _DishEditorScreenState extends ConsumerState<DishEditorScreen> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.dish != null) {
      Future.microtask(() => ref.read(dishEditorProvider.notifier).load(widget.dish!));
    } else if (widget.initialName.isNotEmpty) {
      Future.microtask(() => ref.read(dishEditorProvider.notifier).rename(widget.initialName));
    }
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      await ref.read(saveDishProvider)(ref.read(dishEditorProvider));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) context.toast(ExceptionMapper.message(e));
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final u = ref.watch(unitsProvider);
    final d = ref.watch(dishEditorProvider);
    final n = ref.read(dishEditorProvider.notifier);
    final per = d.perServing;
    return CalmScaffold(
      scroll: true,
      top: TopRow(
        left: const CloseLink(),
        center: Text(widget.dish == null ? 'New dish' : 'Edit dish'),
        right: widget.dish?.id == null
            ? const SizedBox(width: 12)
            : TextLink(
                '···',
                size: 16,
                onTap: () async {
                  final a = await pickOne<String>(
                    context,
                    title: d.name,
                    values: const ['dup', 'del'],
                    label: (a) => a == 'dup' ? 'Duplicate' : 'Delete',
                  );
                  if (a == 'dup') {
                    await ref.read(duplicateDishProvider)(d);
                    if (context.mounted) Navigator.pop(context);
                  } else if (a == 'del' && context.mounted) {
                    if (await confirm(context, title: 'Delete ${d.name}?', confirmLabel: 'Delete', destructive: true)) {
                      await ref.read(deleteDishProvider)(d.id!);
                      if (context.mounted) Navigator.pop(context);
                    }
                  }
                },
              ),
      ),
      bottom: PillButton(
        'Save dish',
        onPressed: d.name.trim().isEmpty || d.ingredients.isEmpty ? null : _save,
        busy: _busy,
      ),
      children: [
        GestureDetector(
          onTap: () async {
            final t = await promptText(context, title: 'Dish name', initial: d.name);
            if (t != null) n.rename(t.trim());
          },
          child: Padding(
            padding: const EdgeInsets.only(top: 30),
            child: Text(
              d.name.isEmpty ? 'Name this dish' : d.name,
              style: AppText.title(c).copyWith(color: d.name.isEmpty ? c.mute : c.text),
            ),
          ),
        ),
        Row(
          children: [
            Expanded(child: SubText('${d.totalGrams.round()} g in total · ${u.energyWithUnit(d.total.kcal)}')),
            GestureDetector(
              onTap: n.toggleFavorite,
              child: Text(
                d.favorite ? '★ favorite' : '☆ favorite',
                style: AppText.small(c).copyWith(color: d.favorite ? c.accent : c.mute),
              ),
            ),
          ],
        ),
        StepperValue(
          top: 24,
          value: d.servings.trim,
          unit: d.servings == 1 ? 'serving' : 'servings',
          onMinus: () => n.setServings(d.servings - 1 < 1 ? 1 : d.servings - 1),
          onPlus: () => n.setServings(d.servings + 1),
        ),
        StatsRow(top: 22, [
          (u.fmtEnergy(per.kcal), '${u.e} / serving'),
          ('${per.protein.round()} g', 'protein'),
          ('${per.carbs.round()} g', 'carbs'),
          ('${d.gramsPerServing.round()} g', 'per serving'),
        ]),
        SectionLabel('Ingredients', trailing: TextLink('＋ Add', size: 13, onTap: () => _add(n))),
        Hairlines(
          top: 8,
          children: [
            for (final (i, ing) in d.ingredients.indexed)
              ListRow(
                title: ing.food.name,
                subtitle: '${ing.grams.round()} g · ${macroLine(ing.macros.protein, ing.macros.carbs)}',
                trailingText: u.fmtEnergy(ing.macros.kcal),
                onTap: () async {
                  final v = await promptNumber(context, title: ing.food.name, initial: ing.grams, unit: 'g');
                  if (v == null) return;
                  if (v <= 0) {
                    n.removeAt(i);
                  } else {
                    n.setGrams(i, v);
                  }
                },
                onLongPress: () => n.removeAt(i),
              ),
          ],
        ),
        if (d.ingredients.isEmpty)
          const EmptyState('Add the foods that go into it. Tap a row to change grams, enter 0 to remove.', top: 12),
      ],
    );
  }

  Future<void> _add(DishEditorNotifier n) async {
    final f = await Routes.push<Food>(context, const FoodPickerScreen());
    if (f == null || !mounted) return;
    final g = await promptNumber(context, title: f.name, initial: f.defaultGrams, unit: 'g');
    if (g != null && g > 0) n.add(f, g);
  }
}
