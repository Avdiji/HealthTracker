import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../core/nutrition/state/daily_log_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../../utils/extensions/num_ext.dart';
import '../common/widgets/widgets.dart';

/// Raw kcal and macros without creating a food (F-NU-06).
class QuickAddScreen extends ConsumerStatefulWidget {
  const QuickAddScreen({super.key, required this.meal, required this.day});
  final Meal meal;
  final DateTime day;

  @override
  ConsumerState<QuickAddScreen> createState() => _QuickAddScreenState();
}

class _QuickAddScreenState extends ConsumerState<QuickAddScreen> {
  late Meal _meal = widget.meal;
  final _kcal = TextEditingController();
  final _p = TextEditingController();
  final _c = TextEditingController();
  final _f = TextEditingController();
  final _note = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_kcal, _p, _c, _f, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final u = ref.read(unitsProvider);
    setState(() => _busy = true);
    try {
      await ref.read(quickAddProvider)(
        kcal: u.energyIn(parseNum(_kcal.text) ?? 0),
        protein: parseNum(_p.text) ?? 0,
        carbs: parseNum(_c.text) ?? 0,
        fat: parseNum(_f.text) ?? 0,
        note: _note.text,
        meal: _meal,
        day: widget.day,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) context.toast(ExceptionMapper.message(e));
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = ref.watch(unitsProvider);
    final kcal = parseNum(_kcal.text);
    return CalmScaffold(
      top: const TopRow(left: CloseLink(), center: Text('Quick add'), right: SizedBox(width: 12)),
      bottom: PillButton(
        kcal == null ? 'Add' : 'Add ${kcal.grouped} ${u.e}',
        onPressed: kcal == null || kcal <= 0 ? null : _save,
        busy: _busy,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 28),
          child: Seg<Meal>(
            values: Meal.values,
            selected: _meal,
            label: (m) => m.label,
            onChanged: (m) => setState(() => _meal = m),
          ),
        ),
        const SizedBox(height: 26),
        FieldInput(
          label: u.e,
          controller: _kcal,
          number: true,
          decimal: false,
          autofocus: true,
          onChanged: (_) => setState(() {}),
        ),
        const HeroLabel(['no food is created']),
        const SizedBox(height: 14),
        FieldInput(label: 'Protein', controller: _p, number: true, unit: 'g'),
        FieldInput(label: 'Carbs', controller: _c, number: true, unit: 'g'),
        FieldInput(label: 'Fat · optional', controller: _f, number: true, unit: 'g'),
        FieldInput(label: 'Note · optional', controller: _note, hint: 'Pasta at Luca\'s'),
      ],
    );
  }
}
