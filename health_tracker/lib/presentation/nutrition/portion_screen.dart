import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/theme.dart';
import '../../core/dishes/domain/dish_entity.dart';
import '../../core/foods/domain/food_entity.dart';
import '../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../core/nutrition/state/daily_log_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../../utils/extensions/num_ext.dart';
import '../common/widgets/widgets.dart';

/// Portion picker for a food (grams + serving presets) or a dish (servings). Pops `true` after logging.
class PortionScreen extends ConsumerStatefulWidget {
  const PortionScreen.food({
    super.key,
    required Food this.food,
    required this.meal,
    required this.day,
    this.header,
    this.source = LogSource.food,
  }) : dish = null;
  const PortionScreen.dish({super.key, required Dish this.dish, required this.meal, required this.day})
    : food = null,
      header = null,
      source = LogSource.dish;

  final Food? food;
  final Dish? dish;
  final Meal meal;
  final DateTime day;

  /// Optional widget above the name (e.g. the scanned barcode).
  final Widget? header;
  final LogSource source;

  @override
  ConsumerState<PortionScreen> createState() => _PortionScreenState();
}

class _PortionScreenState extends ConsumerState<PortionScreen> {
  late double _amount = widget.food?.defaultGrams ?? 1;
  bool _busy = false;

  bool get _isDish => widget.dish != null;

  Macros get _macros => _isDish ? widget.dish!.perServing.scale(_amount) : widget.food!.forGrams(_amount);

  Future<void> _add() async {
    setState(() => _busy = true);
    try {
      if (_isDish) {
        await ref.read(logDishProvider)(dish: widget.dish!, servings: _amount, meal: widget.meal, day: widget.day);
      } else {
        await ref.read(logFoodProvider)(
          food: widget.food!,
          grams: _amount,
          meal: widget.meal,
          day: widget.day,
          source: widget.source,
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) context.toast(ExceptionMapper.message(e));
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final u = ref.watch(unitsProvider);
    final f = widget.food;
    final d = widget.dish;
    final presets = f == null ? <Serving>[] : [const Serving('100 g', 100), ...f.servings];
    final m = _macros;
    final mealName = widget.meal.label.toLowerCase();
    return CalmScaffold(
      top: TopRow(left: BackLink('Add to $mealName')),
      bottom: PillButton('Add to $mealName', onPressed: _amount > 0 ? _add : null, busy: _busy),
      children: [
        ?widget.header,
        Padding(
          padding: const EdgeInsets.only(top: 22),
          child: Text(f?.name ?? d!.name, style: AppText.heading(c).copyWith(fontSize: 22)),
        ),
        SubText(
          f != null
              ? [
                  '${u.fmtEnergy(f.kcal100)} ${u.e} / 100 g',
                  if (f.brand.isNotEmpty) f.brand,
                  if (f.source == FoodSource.off) 'Open Food Facts',
                ].join(' · ')
              : '${u.fmtEnergy(d!.perServing.kcal)} ${u.e} / serving · ${d.gramsPerServing.round()} g',
        ),
        StepperValue(
          top: 26,
          value: _isDish ? _amount.trim : _amount.round().toString(),
          unit: _isDish ? (_amount == 1 ? 'serving' : 'servings') : 'grams',
          onMinus: () => setState(() => _amount = (_amount - (_isDish ? 0.5 : 10)).clamp(_isDish ? 0.5 : 5, 5000)),
          onPlus: () => setState(() => _amount = _amount + (_isDish ? 0.5 : 10)),
          onTapValue: () async {
            final v = await promptNumber(
              context,
              title: _isDish ? 'Servings' : 'Grams',
              initial: _amount,
              unit: _isDish ? 'servings' : 'g',
            );
            if (v != null && v > 0) setState(() => _amount = v);
          },
        ),
        if (presets.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Center(
              child: Seg<Serving>(
                values: presets,
                selected: presets.where((s) => s.grams == _amount).firstOrNull,
                label: (s) => s.label,
                onChanged: (s) => setState(() => _amount = s.grams),
              ),
            ),
          ),
        StatsRow(top: 26, [
          (u.fmtEnergy(m.kcal), u.e),
          ('${m.protein.toStringAsFixed(1).replaceAll('.0', '')} g', 'protein'),
          ('${m.carbs.round()} g', 'carbs'),
          ('${m.fat.round()} g', 'fat'),
        ]),
      ],
    );
  }
}
