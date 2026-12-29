import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/theme.dart';
import '../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../core/nutrition/state/daily_log_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../../utils/extensions/date_ext.dart';
import '../../utils/extensions/num_ext.dart';
import '../common/widgets/widgets.dart';

/// Manual activity outside logged workouts, e.g. a long walk (F-NU-04). Lives on the Train tab.
Future<void> showActivitySheet(BuildContext context, {DateTime? day}) =>
    showCalmSheet(context, builder: (_) => _ActivitySheet(day: day ?? Days.today));

class _ActivitySheet extends ConsumerStatefulWidget {
  const _ActivitySheet({required this.day});
  final DateTime day;

  @override
  ConsumerState<_ActivitySheet> createState() => _ActivitySheetState();
}

class _ActivitySheetState extends ConsumerState<_ActivitySheet> {
  final _name = TextEditingController();
  final _kcal = TextEditingController();
  late DateTime _day = widget.day.dateOnly;

  @override
  void dispose() {
    _name.dispose();
    _kcal.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final u = ref.read(unitsProvider);
    try {
      await ref.read(addActivityProvider)(
        ActivityEntry(
          day: _day,
          name: _name.text.trim().isEmpty ? l10n.activity : _name.text.trim(),
          kcal: u.energyIn(parseNum(_kcal.text, whole: true) ?? 0),
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) context.toast(ExceptionMapper.message(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final u = ref.watch(unitsProvider);
    final list = ref.watch(activitiesRangeProvider((_day, _day))).value ?? const [];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.activity, style: AppText.heading(c)),
        SubText(l10n.activitySub),
        FieldRow(
          top: 12,
          label: l10n.day,
          value: _day.isToday ? l10n.today : DateFmt.dayLong(_day),
          onTap: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: _day,
              firstDate: DateTime(2020),
              lastDate: Days.today,
            );
            if (d != null) setState(() => _day = d.dateOnly);
          },
        ),
        if (list.isNotEmpty)
          Hairlines(
            top: 8,
            children: [
              for (final a in list)
                ListRow(
                  title: a.name,
                  trailingText: u.energyWithUnit(a.kcal),
                  onDelete: () async {
                    if (await confirmDelete(context, a.name)) await ref.read(nutritionDeleteActivity)(a.id!);
                  },
                ),
            ],
          ),
        FieldInput(label: l10n.what, controller: _name, hint: l10n.activityHint),
        FieldInput(label: l10n.burned, controller: _kcal, number: true, decimal: false, unit: u.e),
        const SizedBox(height: 20),
        PillButton(l10n.addActivity, onPressed: _add),
      ],
    );
  }
}
