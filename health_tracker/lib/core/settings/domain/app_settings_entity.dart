import '../../../utils/formatters/units.dart';

enum ThemePref { light, dark, system }

final class AppSettings {
  const AppSettings({
    this.theme = ThemePref.system,
    this.weightUnit = WeightUnit.kg,
    this.energyUnit = EnergyUnit.kcal,
    this.lengthUnit = LengthUnit.cm,
    this.showFat = false,
    this.defaultRestSec = 120,
    this.restSound = true,
    this.onboarded = false,
  });

  final ThemePref theme;
  final WeightUnit weightUnit;
  final EnergyUnit energyUnit;
  final LengthUnit lengthUnit;
  final bool showFat;
  final int defaultRestSec;
  final bool restSound;
  final bool onboarded;

  Units get units => Units(weight: weightUnit, energy: energyUnit, length: lengthUnit);

  AppSettings copyWith({
    ThemePref? theme,
    WeightUnit? weightUnit,
    EnergyUnit? energyUnit,
    LengthUnit? lengthUnit,
    bool? showFat,
    int? defaultRestSec,
    bool? restSound,
    bool? onboarded,
  }) => AppSettings(
    theme: theme ?? this.theme,
    weightUnit: weightUnit ?? this.weightUnit,
    energyUnit: energyUnit ?? this.energyUnit,
    lengthUnit: lengthUnit ?? this.lengthUnit,
    showFat: showFat ?? this.showFat,
    defaultRestSec: defaultRestSec ?? this.defaultRestSec,
    restSound: restSound ?? this.restSound,
    onboarded: onboarded ?? this.onboarded,
  );

  Map<String, dynamic> toJson() => {
    'theme': theme.name,
    'weight_unit': weightUnit.name,
    'energy_unit': energyUnit.name,
    'length_unit': lengthUnit.name,
    'show_fat': showFat,
    'default_rest_sec': defaultRestSec,
    'rest_sound': restSound,
    'onboarded': onboarded,
  };

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
    theme: ThemePref.values.byName(j['theme'] as String? ?? 'system'),
    weightUnit: WeightUnit.values.byName(j['weight_unit'] as String? ?? 'kg'),
    energyUnit: EnergyUnit.values.byName(j['energy_unit'] as String? ?? 'kcal'),
    lengthUnit: LengthUnit.values.byName(j['length_unit'] as String? ?? 'cm'),
    showFat: j['show_fat'] as bool? ?? false,
    defaultRestSec: j['default_rest_sec'] as int? ?? 120,
    restSound: j['rest_sound'] as bool? ?? true,
    onboarded: j['onboarded'] as bool? ?? false,
  );
}
