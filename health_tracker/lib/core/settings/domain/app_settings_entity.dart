import '../../../utils/formatters/units.dart';
import 'app_language.dart';

enum ThemePref { light, dark, system }

final class AppSettings {
  const AppSettings({
    this.language,
    this.theme = ThemePref.system,
    this.weightUnit = WeightUnit.kg,
    this.energyUnit = EnergyUnit.kcal,
    this.lengthUnit = LengthUnit.cm,
    this.showFat = false,
    this.onboarded = false,
  });

  /// Null follows the phone, with English for languages the app doesn't have.
  final AppLanguage? language;
  final ThemePref theme;
  final WeightUnit weightUnit;
  final EnergyUnit energyUnit;
  final LengthUnit lengthUnit;
  final bool showFat;
  final bool onboarded;

  Units get units => Units(weight: weightUnit, energy: energyUnit, length: lengthUnit);

  AppSettings withLanguage(AppLanguage? v) => AppSettings(
    language: v,
    theme: theme,
    weightUnit: weightUnit,
    energyUnit: energyUnit,
    lengthUnit: lengthUnit,
    showFat: showFat,
    onboarded: onboarded,
  );

  AppSettings copyWith({
    ThemePref? theme,
    WeightUnit? weightUnit,
    EnergyUnit? energyUnit,
    LengthUnit? lengthUnit,
    bool? showFat,
    bool? onboarded,
  }) => AppSettings(
    language: language,
    theme: theme ?? this.theme,
    weightUnit: weightUnit ?? this.weightUnit,
    energyUnit: energyUnit ?? this.energyUnit,
    lengthUnit: lengthUnit ?? this.lengthUnit,
    showFat: showFat ?? this.showFat,
    onboarded: onboarded ?? this.onboarded,
  );

  Map<String, dynamic> toJson() => {
    if (language != null) 'language': language!.name,
    'theme': theme.name,
    'weight_unit': weightUnit.name,
    'energy_unit': energyUnit.name,
    'length_unit': lengthUnit.name,
    'show_fat': showFat,
    'onboarded': onboarded,
  };

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
    language: AppLanguage.values.asNameMap()[j['language']],
    theme: ThemePref.values.byName(j['theme'] as String? ?? 'system'),
    weightUnit: WeightUnit.values.byName(j['weight_unit'] as String? ?? 'kg'),
    energyUnit: EnergyUnit.values.byName(j['energy_unit'] as String? ?? 'kcal'),
    lengthUnit: LengthUnit.values.byName(j['length_unit'] as String? ?? 'cm'),
    showFat: j['show_fat'] as bool? ?? false,
    onboarded: j['onboarded'] as bool? ?? false,
  );
}
