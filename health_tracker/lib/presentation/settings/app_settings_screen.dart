import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/theme.dart';
import '../../core/settings/domain/app_language.dart';
import '../../core/settings/domain/app_settings_entity.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../services/android/app_info.dart';
import '../../utils/formatters/units.dart';
import '../common/widgets/widgets.dart';

/// Language, theme, units and macros shown.
class AppSettingsScreen extends ConsumerWidget {
  const AppSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final s = ref.watch(settingsProvider).value;
    if (s == null) return const Scaffold(body: SizedBox.shrink());
    final upd = ref.read(updateSettingsProvider);
    Widget seg<T>(String title, List<T> values, T? selected, String Function(T) label, AppSettings Function(T) apply) =>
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
      top: TopRow(left: BackLink(l10n.navMe)),
      children: [
        ScreenTitle(l10n.settings),
        const SizedBox(height: 18),
        FieldRow(
          label: l10n.language,
          value: s.language?.nativeName ?? l10n.auto,
          onTap: () async {
            // A record, because "Auto" is null and so is a closed sheet.
            final picked = await pickOne<(AppLanguage?,)>(
              context,
              title: l10n.language,
              values: [(null,), for (final l in AppLanguage.values) (l,)],
              label: (l) => l.$1?.nativeName ?? l10n.auto,
              selected: (s.language,),
            );
            if (picked != null) await upd((x) => x.withLanguage(picked.$1));
          },
        ),
        seg<ThemePref>(
          l10n.theme,
          ThemePref.values,
          s.theme,
          (t) => switch (t) {
            ThemePref.light => l10n.themeLight,
            ThemePref.dark => l10n.themeDark,
            ThemePref.system => l10n.auto,
          },
          (t) => s.copyWith(theme: t),
        ),
        seg<WeightUnit>(l10n.weight, WeightUnit.values, s.weightUnit, (w) => w.label, (w) => s.copyWith(weightUnit: w)),
        seg<EnergyUnit>(l10n.energy, EnergyUnit.values, s.energyUnit, (e) => e.label, (e) => s.copyWith(energyUnit: e)),
        seg<LengthUnit>(l10n.length, LengthUnit.values, s.lengthUnit, (l) => l.label, (l) => s.copyWith(lengthUnit: l)),
        SwitchRow(
          title: l10n.showFat,
          subtitle: l10n.showFatSub,
          value: s.showFat,
          onChanged: (v) => upd((x) => x.copyWith(showFat: v)),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 30),
          child: Text(l10n.appFooter(l10n.appName, AppInfo.version), style: AppText.tiny(c)),
        ),
      ],
    );
  }
}
