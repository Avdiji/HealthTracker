import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../core/settings/domain/app_settings_entity.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../utils/formatters/units.dart';
import '../common/widgets/widgets.dart';

/// Units, theme, macros shown, default rest.
class AppSettingsScreen extends ConsumerWidget {
  const AppSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final s = ref.watch(settingsProvider).value;
    if (s == null) return const Scaffold(body: SizedBox.shrink());
    final upd = ref.read(updateSettingsProvider);
    Widget seg<T>(String title, List<T> values, T selected, String Function(T) label, AppSettings Function(T) apply) =>
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.line)),
          ),
          child: Row(
            children: [
              Expanded(child: Text(title, style: AppText.body(c))),
              Seg<T>(values: values, selected: selected, label: label, onChanged: (v) => upd((_) => apply(v))),
            ],
          ),
        );
    return CalmScaffold(
      scroll: true,
      top: const TopRow(left: BackLink('Me')),
      children: [
        const ScreenTitle('Settings'),
        const SizedBox(height: 18),
        seg<ThemePref>(
          'Theme',
          ThemePref.values,
          s.theme,
          (t) => switch (t) {
            ThemePref.light => 'Light',
            ThemePref.dark => 'Dark',
            ThemePref.system => 'Auto',
          },
          (t) => s.copyWith(theme: t),
        ),
        seg<WeightUnit>('Weight', WeightUnit.values, s.weightUnit, (w) => w.name, (w) => s.copyWith(weightUnit: w)),
        seg<EnergyUnit>(
          'Energy',
          EnergyUnit.values,
          s.energyUnit,
          (e) => e == EnergyUnit.kcal ? 'kcal' : 'kJ',
          (e) => s.copyWith(energyUnit: e),
        ),
        seg<LengthUnit>(
          'Length',
          LengthUnit.values,
          s.lengthUnit,
          (l) => l == LengthUnit.cm ? 'cm' : 'in',
          (l) => s.copyWith(lengthUnit: l),
        ),
        ListRow(
          title: 'Show fat',
          subtitle: 'In the food log and macros',
          trailing: CalmSwitch(
            value: s.showFat,
            onChanged: (v) => upd((x) => x.copyWith(showFat: v)),
          ),
        ),
        FieldRow(
          label: 'Default rest',
          value: '${s.defaultRestSec}',
          unit: 'sec',
          onTap: () async {
            final v = await promptNumber(
              context,
              title: 'Default rest',
              initial: s.defaultRestSec.toDouble(),
              unit: 'sec',
              decimal: false,
            );
            if (v != null && v >= 0) await upd((x) => x.copyWith(defaultRestSec: v.round()));
          },
        ),
        ListRow(
          title: 'Vibrate when rest ends',
          trailing: CalmSwitch(
            value: s.restSound,
            onChanged: (v) => upd((x) => x.copyWith(restSound: v)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 30),
          child: Text(
            '${AppConstants.appName} ${AppConstants.appVersion} · all data stays on this phone',
            style: AppText.tiny(c),
          ),
        ),
      ],
    );
  }
}
