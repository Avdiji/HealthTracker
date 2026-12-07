import '../../../utils/extensions/date_ext.dart';

enum Measure {
  weight('Weight'),
  waist('Waist'),
  chest('Chest'),
  arm('Arm'),
  hips('Hips');

  const Measure(this.label);
  final String label;
}

/// Body weight and measurements of one day (F-PR-03). Lengths in cm, weight in kg.
final class BodyEntry {
  const BodyEntry({
    this.id,
    required this.day,
    this.weight,
    this.waist,
    this.chest,
    this.arm,
    this.hips,
    this.note = '',
    this.source = 'manual',
  });

  final int? id;
  final DateTime day;
  final double? weight;
  final double? waist;
  final double? chest;
  final double? arm;
  final double? hips;
  final String note;
  final String source;

  double? value(Measure m) => switch (m) {
    Measure.weight => weight,
    Measure.waist => waist,
    Measure.chest => chest,
    Measure.arm => arm,
    Measure.hips => hips,
  };

  bool get hasMeasurements => waist != null || chest != null || arm != null || hips != null;

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': day.dayKey,
    if (weight != null) 'weight_kg': weight,
    if (waist != null) 'waist_cm': waist,
    if (chest != null) 'chest_cm': chest,
    if (arm != null) 'arm_cm': arm,
    if (hips != null) 'hips_cm': hips,
    if (note.isNotEmpty) 'note': note,
  };
}
