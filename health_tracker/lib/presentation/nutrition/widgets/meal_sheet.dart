import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/routes.dart';
import '../../../config/theme.dart';
import '../../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../../core/nutrition/state/daily_log_provider.dart';
import '../../../core/settings/state/settings_provider.dart';
import '../../../utils/formatters/units.dart';
import '../../common/widgets/widgets.dart';
import '../add_food_screen.dart';

/// Entries of one meal: change the amount, move to another meal, save for later, delete.
Future<void> showMealSheet(BuildContext context, {required DateTime day, required Meal meal}) => showCalmSheet(
  context,
  builder: (_) => _MealSheet(day: day, meal: meal),
);

class _MealSheet extends ConsumerWidget {
  const _MealSheet({required this.day, required this.meal});
  final DateTime day;
  final Meal meal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final u = ref.watch(unitsProvider);
    final entries = ref.watch(daySummaryProvider(day)).entries.where((e) => e.meal == meal).toList();
    final total = entries.fold<double>(0, (a, e) => a + e.macros.kcal);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(meal.label, style: AppText.heading(c))),
            Text(u.energyWithUnit(total), style: AppText.label(c)),
          ],
        ),
        const SizedBox(height: 12),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            children: [
              Hairlines(
                children: [
                  for (final e in entries)
                    ListRow(
                      title: e.name,
                      subtitle: [
                        e.amountLabel,
                        macroLine(e.macros.protein, e.macros.carbs),
                        if (e.source == LogSource.claude) 'from Claude',
                        if (e.note.isNotEmpty) e.note,
                      ].where((x) => x.isNotEmpty).join(' · '),
                      trailingText: u.fmtEnergy(e.macros.kcal),
                      menu: true,
                      onTap: () => _edit(context, ref, e),
                    ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: OutlinePill(
            '＋ Add to ${meal.label.toLowerCase()}',
            onPressed: () {
              Navigator.pop(context);
              Routes.push(context, AddFoodScreen(meal: meal, day: day));
            },
          ),
        ),
      ],
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, FoodLogEntry e) async {
    final action = await pickOne<String>(
      context,
      title: e.name,
      values: [if (e.grams != null || e.servings != null) 'amount', 'move', 'save', 'delete'],
      danger: 'delete',
      label: (a) => switch (a) {
        'amount' => e.servings != null ? 'Change servings' : 'Change grams',
        'move' => 'Move to another meal',
        'save' => 'Save for later',
        _ => 'Delete',
      },
    );
    if (!context.mounted || action == null) return;
    switch (action) {
      case 'amount':
        final v = await promptNumber(
          context,
          title: e.servings != null ? 'Servings' : 'Grams',
          initial: e.servings ?? e.grams,
          unit: e.servings != null ? 'servings' : 'g',
        );
        if (v != null && v > 0) {
          await ref.read(updateLogEntryProvider)(
            e,
            grams: e.servings == null ? v : null,
            servings: e.servings != null ? v : null,
          );
        }
      case 'move':
        final m = await pickOne<Meal>(
          context,
          title: 'Move to',
          values: Meal.values,
          label: (m) => m.label,
          selected: e.meal,
        );
        if (m != null) await ref.read(updateLogEntryProvider)(e, meal: m);
      case 'save':
        await ref.read(saveEntryForLaterProvider)(e);
        if (context.mounted) context.toast('Saved ${e.name} for later');
      default:
        if (await confirmDelete(context, e.name)) await ref.read(deleteLogEntryProvider)(e.id!);
    }
  }
}
