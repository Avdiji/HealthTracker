import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/routes.dart';
import '../../core/foods/domain/food_entity.dart';
import '../../core/foods/state/food_search_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../common/widgets/widgets.dart';
import 'food_editor_screen.dart';

/// Picks one food; pops it.
class FoodPickerScreen extends ConsumerStatefulWidget {
  const FoodPickerScreen({super.key});

  @override
  ConsumerState<FoodPickerScreen> createState() => _FoodPickerScreenState();
}

class _FoodPickerScreenState extends ConsumerState<FoodPickerScreen> {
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
        left: const CloseLink(),
        center: const Text('Add ingredient'),
        right: TextLink(
          '＋ New',
          size: 13,
          onTap: () => Routes.push(context, FoodEditorScreen(initialName: _q.text.trim())),
        ),
      ),
      children: [
        SearchInput(controller: _q, hint: 'Search foods', autofocus: true, onChanged: (_) => setState(() {})),
        AsyncView(
          ref.watch(foodsProvider),
          builder: (all) => Hairlines(
            top: 12,
            children: [
              for (final Food f in all.where((f) => q.isEmpty || f.displayName.toLowerCase().contains(q)).take(100))
                ListRow(
                  title: f.displayName,
                  subtitle: '100 g',
                  trailingText: u.fmtEnergy(f.kcal100),
                  onTap: () => Navigator.pop(context, f),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
