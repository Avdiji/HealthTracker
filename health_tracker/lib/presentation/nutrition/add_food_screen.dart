import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/assistant/state/assistant_connection_provider.dart';
import '../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../core/saved_foods/domain/saved_food_entity.dart';
import '../../core/saved_foods/state/saved_food_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../utils/formatters/units.dart';
import '../common/widgets/widgets.dart';
import '../food_scan/barcode_scan_screen.dart';
import '../food_scan/photo_capture_screen.dart';
import 'entry_screen.dart';

/// Add one entry: from Saved, a new entry, a barcode or a photo (Claude). Every entry stands alone.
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
    final claude = ref.watch(assistantAvailableProvider);
    final q = _q.text.trim();
    final logTo = (_meal, widget.day);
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
            _Act('▥', 'Barcode', () => _open(BarcodeScanScreen(logTo: logTo))),
            if (claude) _Act('◎', 'Photo → Claude', () => _open(PhotoCaptureScreen(meal: _meal, day: widget.day))),
            _Act('＋', 'New entry', () => _open(EntryScreen(logTo: logTo))),
          ],
        ),
      ),
      children: [
        SearchInput(controller: _q, hint: 'Search saved', autofocus: false, onChanged: (_) => setState(() {})),
        AsyncView(
          ref.watch(savedFoodsProvider),
          builder: (all) {
            final lq = q.toLowerCase();
            final hits = all.where((s) => lq.isEmpty || s.name.toLowerCase().contains(lq)).toList();
            // Names that start with the query first, keeping the repo order (favorites, recent) inside each group.
            final sorted = [
              ...hits.where((s) => s.name.toLowerCase().startsWith(lq)),
              ...hits.where((s) => !s.name.toLowerCase().startsWith(lq)),
            ];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Hairlines(
                  top: 12,
                  children: [
                    for (final s in sorted.take(100)) _row(s, u, logTo),
                    ListRow(
                      title: '',
                      titleWidget: Text(
                        q.isEmpty ? '＋ New entry' : '＋ New entry “$q”',
                        style: TextStyle(color: c.accent, fontSize: 15),
                      ),
                      onTap: () => _open(
                        EntryScreen(
                          logTo: logTo,
                          draft: EntryDraft(name: q),
                        ),
                      ),
                    ),
                  ],
                ),
                if (all.isEmpty)
                  const EmptyState(
                    'Nothing saved yet. Switch on “Save for later” on an entry to find it here next time.',
                    top: 12,
                  )
                else if (sorted.isEmpty)
                  const EmptyState('No match in Saved. Add it as a new entry or scan the barcode.', top: 12),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _row(SavedFood s, Units u, (Meal, DateTime) logTo) => ListRow(
    title: '${s.favorite ? '★ ' : ''}${s.name}',
    subtitle: [if (s.grams != null) '${s.grams!.round()} g', macroLine(s.macros.protein, s.macros.carbs)].join(' · '),
    trailingText: u.fmtEnergy(s.macros.kcal),
    onTap: () => _open(EntryScreen(logTo: logTo, draft: EntryDraft.fromSaved(s))),
  );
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
