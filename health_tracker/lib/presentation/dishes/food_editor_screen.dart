import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/foods/domain/food_entity.dart';
import '../../core/foods/state/food_search_provider.dart';
import '../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../core/nutrition/state/daily_log_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../../utils/extensions/num_ext.dart';
import '../common/widgets/widgets.dart';

/// Create or edit a food, values per 100 g (F-NU-07). Plain "Save" only stores it in my foods.
/// With [logTo] there is also "Save and add", which logs it right away (pops `true`).
class FoodEditorScreen extends ConsumerStatefulWidget {
  const FoodEditorScreen({super.key, this.food, this.initialName = '', this.initialBarcode, this.logTo});
  final Food? food;
  final String initialName;
  final String? initialBarcode;
  final (Meal, DateTime)? logTo;

  @override
  ConsumerState<FoodEditorScreen> createState() => _FoodEditorScreenState();
}

class _FoodEditorScreenState extends ConsumerState<FoodEditorScreen> {
  late final _name = TextEditingController(text: widget.food?.name ?? widget.initialName);
  late final _brand = TextEditingController(text: widget.food?.brand ?? '');
  late final _kcal = TextEditingController(text: widget.food?.kcal100.trim ?? '');
  late final _p = TextEditingController(text: widget.food?.protein100.trim ?? '');
  late final _c = TextEditingController(text: widget.food?.carbs100.trim ?? '');
  late final _f = TextEditingController(text: widget.food?.fat100.trim ?? '');
  late final _servingLabel = TextEditingController(
    text: (widget.food?.servings.isEmpty ?? true) ? '' : widget.food!.servings.first.label,
  );
  late final _servingGrams = TextEditingController(
    text: (widget.food?.servings.isEmpty ?? true) ? '' : widget.food!.servings.first.grams.trim,
  );
  late final _grams = TextEditingController(text: '100');
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _brand, _kcal, _p, _c, _f, _servingLabel, _servingGrams, _grams]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save({bool log = false}) async {
    final u = ref.read(unitsProvider);
    setState(() => _busy = true);
    try {
      final sg = parseNum(_servingGrams.text);
      final food = Food(
        id: widget.food?.id,
        name: _name.text.trim(),
        brand: _brand.text.trim(),
        kcal100: u.energyIn(parseNum(_kcal.text) ?? 0),
        protein100: parseNum(_p.text) ?? 0,
        carbs100: parseNum(_c.text) ?? 0,
        fat100: parseNum(_f.text) ?? 0,
        servings: [
          if (sg != null && sg > 0)
            Serving(_servingLabel.text.trim().isEmpty ? '1 serving · ${sg.trim} g' : _servingLabel.text.trim(), sg),
          ...?widget.food?.servings.skip(1),
        ],
        barcode: widget.food?.barcode ?? widget.initialBarcode,
        source: widget.food?.source ?? FoodSource.manual,
        favorite: widget.food?.favorite ?? false,
      );
      final id = await ref.read(saveFoodProvider)(food);
      if (log && widget.logTo != null) {
        final (meal, day) = widget.logTo!;
        await ref.read(logFoodProvider)(
          food: food.copyWith(id: id),
          grams: parseNum(_grams.text) ?? 100,
          meal: meal,
          day: day,
        );
      }
      if (mounted) Navigator.pop(context, log);
    } catch (e) {
      if (mounted) context.toast(ExceptionMapper.message(e));
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = ref.watch(unitsProvider);
    final editing = widget.food?.id != null;
    return CalmScaffold(
      scroll: true,
      top: TopRow(
        left: const CloseLink(),
        center: Text(editing ? 'Edit food' : 'New food'),
        right: editing
            ? TextLink(
                'Delete',
                size: 13,
                onTap: () async {
                  if (await confirm(
                    context,
                    title: 'Delete ${widget.food!.name}?',
                    message: 'Logged entries keep their values.',
                    confirmLabel: 'Delete',
                    destructive: true,
                  )) {
                    await ref.read(deleteFoodProvider)(widget.food!.id!);
                    if (context.mounted) Navigator.pop(context);
                  }
                },
              )
            : const SizedBox(width: 12),
      ),
      bottom: widget.logTo == null
          ? PillButton('Save', onPressed: _save, busy: _busy)
          : Row(
              children: [
                Expanded(child: OutlinePill('Save', onPressed: _busy ? null : _save)),
                const SizedBox(width: 12),
                Expanded(
                  child: PillButton('Save and add', onPressed: () => _save(log: true), busy: _busy),
                ),
              ],
            ),
      children: [
        const SizedBox(height: 22),
        FieldInput(label: 'Name', controller: _name, autofocus: widget.food == null && widget.initialName.isEmpty),
        FieldInput(label: 'Brand · optional', controller: _brand),
        if (widget.initialBarcode != null) SubText('Barcode ${widget.initialBarcode}', top: 8),
        const SectionLabel('Per 100 g'),
        FieldInput(label: 'Energy', controller: _kcal, number: true, unit: u.e),
        FieldInput(label: 'Protein', controller: _p, number: true, unit: 'g'),
        FieldInput(label: 'Carbs', controller: _c, number: true, unit: 'g'),
        FieldInput(label: 'Fat', controller: _f, number: true, unit: 'g'),
        const SectionLabel('Serving · optional'),
        FieldInput(label: 'Label', controller: _servingLabel, hint: '1 cup'),
        FieldInput(label: 'Weight', controller: _servingGrams, number: true, unit: 'g'),
        if (widget.logTo != null) ...[
          SectionLabel('If you add it to ${widget.logTo!.$1.label.toLowerCase()}'),
          FieldInput(label: 'Amount', controller: _grams, number: true, unit: 'g'),
        ],
      ],
    );
  }
}
