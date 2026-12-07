import '../extensions/num_ext.dart';

enum WeightUnit { kg, lb }

enum EnergyUnit { kcal, kj }

enum LengthUnit { cm, inch }

/// Converts between the stored metric values (kg, kcal, cm) and the units the user picked (F-DS-05).
final class Units {
  const Units({this.weight = WeightUnit.kg, this.energy = EnergyUnit.kcal, this.length = LengthUnit.cm});

  final WeightUnit weight;
  final EnergyUnit energy;
  final LengthUnit length;

  static const _lbPerKg = 2.2046226218;
  static const _kjPerKcal = 4.184;
  static const _cmPerInch = 2.54;

  String get w => weight == WeightUnit.kg ? 'kg' : 'lb';
  String get e => energy == EnergyUnit.kcal ? 'kcal' : 'kJ';
  String get l => length == LengthUnit.cm ? 'cm' : 'in';

  /// Stored kg → display value.
  double weightOut(double kg) => weight == WeightUnit.kg ? kg : kg * _lbPerKg;

  /// Display value → stored kg.
  double weightIn(double v) => weight == WeightUnit.kg ? v : v / _lbPerKg;

  double energyOut(double kcal) => energy == EnergyUnit.kcal ? kcal : kcal * _kjPerKcal;
  double energyIn(double v) => energy == EnergyUnit.kcal ? v : v / _kjPerKcal;

  double lengthOut(double cm) => length == LengthUnit.cm ? cm : cm / _cmPerInch;
  double lengthIn(double v) => length == LengthUnit.cm ? v : v * _cmPerInch;

  /// Step used by weight steppers in the logger.
  double get weightStep => weight == WeightUnit.kg ? 2.5 : 5;

  /// "107.5" (no unit).
  String fmtWeight(double kg) => weightOut(kg).roundTo(0.1).trim;

  /// "78.4 kg"
  String weightWithUnit(double kg) => '${fmtWeight(kg)} $w';

  /// "2,350" (no unit).
  String fmtEnergy(double kcal) => energyOut(kcal).grouped;

  /// "2,350 kcal"
  String energyWithUnit(double kcal) => '${fmtEnergy(kcal)} $e';

  String fmtLength(double cm) => lengthOut(cm).toStringAsFixed(1);
}

/// "P 14 · C 68 · F 12"
String macroLine(double protein, double carbs, [double? fat]) {
  final parts = ['P ${protein.round()}', 'C ${carbs.round()}'];
  if (fat != null) parts.add('F ${fat.round()}');
  return parts.join(' · ');
}
