import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/theme.dart';
import '../../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../../core/nutrition/state/daily_log_provider.dart';
import '../../../core/settings/state/settings_provider.dart';
import '../../../utils/exceptions/exception_mapper.dart';
import '../../../utils/extensions/date_ext.dart';
import '../../../utils/extensions/num_ext.dart';
import '../../common/widgets/widgets.dart';

/// Manual activity outside workouts, e.g. a long walk (F-NU-04).
Future<void> showActivitySheet(BuildContext context, {required DateTime day}) =>
    showCalmSheet(context, builder: (_) => _ActivitySheet(day: day));

class _ActivitySheet extends ConsumerStatefulWidget {
  const _ActivitySheet({required this.day});
  final DateTime day;

  @override
  ConsumerState<_ActivitySheet> createState() => _ActivitySheetState();
}

class _ActivitySheetState extends ConsumerState<_ActivitySheet> {
  final _name = TextEditingController();
  final _kcal = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _kcal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final u = ref.watch(unitsProvider);
    final d = widget.day.dateOnly;
    final list = ref.watch(activitiesRangeProvider((d, d))).value ?? const [];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Activity', style: AppText.heading(c)),
        const SubText('Burned outside logged workouts, e.g. a long walk or a bike ride.'),
        if (list.isNotEmpty)
          Hairlines(
            top: 12,
            children: [
              for (final a in list)
                ListRow(
                  title: a.name,
                  trailingText: u.energyWithUnit(a.kcal),
                  trailing: GestureDetector(
                    onTap: () => ref.read(nutritionDeleteActivity)(a.id!),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Text('✕', style: TextStyle(color: c.mute)),
                    ),
                  ),
                ),
            ],
          ),
        FieldInput(label: 'What', controller: _name, hint: 'Walk 45 min'),
        FieldInput(label: 'Burned', controller: _kcal, number: true, decimal: false, unit: u.e),
        const SizedBox(height: 20),
        PillButton(
          'Add activity',
          onPressed: () async {
            try {
              await ref.read(addActivityProvider)(
                ActivityEntry(
                  day: d,
                  name: _name.text.trim().isEmpty ? 'Activity' : _name.text.trim(),
                  kcal: u.energyIn(parseNum(_kcal.text) ?? 0),
                ),
              );
              if (context.mounted) Navigator.pop(context);
            } catch (e) {
              if (context.mounted) context.toast(ExceptionMapper.message(e));
            }
          },
        ),
      ],
    );
  }
}
