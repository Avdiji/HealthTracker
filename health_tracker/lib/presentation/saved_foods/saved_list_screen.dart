import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../core/saved_foods/domain/saved_food_entity.dart';
import '../../core/saved_foods/state/saved_food_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../utils/extensions/date_ext.dart';
import '../../utils/formatters/units.dart';
import '../common/widgets/widgets.dart';
import '../food_scan/barcode_scan_screen.dart';
import '../nutrition/entry_screen.dart';

enum _New { enter, barcode }

/// Saved (F-NU-08): what the user chose to keep. One flat list, no foods vs dishes. Creating or editing here never
/// logs anything; "Log" on a row adds a new, independent entry to today.
class SavedListScreen extends ConsumerStatefulWidget {
  const SavedListScreen({super.key});

  @override
  ConsumerState<SavedListScreen> createState() => _SavedListScreenState();
}

class _SavedListScreenState extends ConsumerState<SavedListScreen> {
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _new() async {
    final a = await pickOne<_New>(
      context,
      title: 'New saved item',
      values: _New.values,
      label: (a) => a == _New.enter ? 'Enter values' : 'Scan barcode',
    );
    if (!mounted || a == null) return;
    await Routes.push<void>(
      context,
      a == _New.enter ? EntryScreen.saved(draft: EntryDraft(name: _q.text.trim())) : const BarcodeScanScreen(),
    );
  }

  /// Opens the entry for today, at the meal that fits the current time.
  Future<void> _log(SavedFood s) async {
    final added = await Routes.push<bool>(
      context,
      EntryScreen(logTo: (Meal.forTime(DateTime.now()), Days.today), draft: EntryDraft.fromSaved(s)),
    );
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
        const ScreenTitle('Saved', top: 26, size: 22),
        SearchInput(controller: _q, hint: 'Search', onChanged: (_) => setState(() {}), top: 18),
        AsyncView(
          ref.watch(savedFoodsProvider),
          builder: (all) {
            final list = all.where((s) => q.isEmpty || s.name.toLowerCase().contains(q)).toList();
            if (list.isEmpty) {
              return EmptyState(
                all.isEmpty
                    ? 'Nothing saved yet. Switch on “Save for later” when you log something, or add it with ＋ New.'
                    : 'No match.',
              );
            }
            return Hairlines(top: 12, children: [for (final s in list.take(300)) _row(s, u)]);
          },
        ),
      ],
    );
  }

  Widget _row(SavedFood s, Units u) => ListRow(
    title: '${s.favorite ? '★ ' : ''}${s.name}',
    subtitle: [
      '${u.fmtEnergy(s.macros.kcal)} ${u.e}',
      if (s.grams != null) '${s.grams!.round()} g',
      macroLine(s.macros.protein, s.macros.carbs),
      if (s.source == SavedFoodSource.off) 'Open Food Facts',
    ].join(' · '),
    onTap: () => Routes.push(context, EntryScreen.saved(saved: s)),
    trailing: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _log(s),
      child: Padding(
        padding: const EdgeInsets.only(left: 16),
        child: Text('Log', style: AppText.link(context.c).copyWith(fontSize: 13)),
      ),
    ),
  );
}
