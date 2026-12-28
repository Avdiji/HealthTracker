enum TrackingType {
  repsWeight('reps × kg'),
  reps('reps'),
  time('time'),
  distance('distance');

  const TrackingType(this.label);
  final String label;
}

enum ExerciseCategory {
  legs('Legs'),
  push('Push'),
  pull('Pull'),
  core('Core'),
  cardio('Cardio'),
  other('Other');

  const ExerciseCategory(this.label);
  final String label;
}

/// User-defined exercise (F-WO-01).
final class Exercise {
  const Exercise({
    this.id,
    required this.name,
    this.muscleGroups = const [],
    this.equipment = '',
    this.category = ExerciseCategory.other,
    this.trackingType = TrackingType.repsWeight,
    this.unit = 'kg',
    this.notes = '',
    this.source = 'manual',
  });

  final int? id;
  final String name;
  final List<String> muscleGroups;
  final String equipment;
  final ExerciseCategory category;
  final TrackingType trackingType;

  /// kg for weights, m / km for distance.
  final String unit;
  final String notes;
  final String source;

  /// "Quads, glutes · barbell"; the tracking type when neither is set.
  String get shortSubtitle {
    final parts = [if (muscleGroups.isNotEmpty) _cap(muscleGroups.join(', ')), if (equipment.isNotEmpty) equipment];
    return parts.isEmpty ? trackingType.label : parts.join(' · ');
  }

  /// "Quads, glutes · barbell · reps × kg"
  String get subtitle => [
    if (muscleGroups.isNotEmpty) _cap(muscleGroups.join(', ')),
    if (equipment.isNotEmpty) equipment,
    trackingType.label,
  ].join(' · ');

  static String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  Exercise copyWith({
    int? id,
    String? name,
    List<String>? muscleGroups,
    String? equipment,
    ExerciseCategory? category,
    TrackingType? trackingType,
    String? unit,
    String? notes,
    String? source,
  }) => Exercise(
    id: id ?? this.id,
    name: name ?? this.name,
    muscleGroups: muscleGroups ?? this.muscleGroups,
    equipment: equipment ?? this.equipment,
    category: category ?? this.category,
    trackingType: trackingType ?? this.trackingType,
    unit: unit ?? this.unit,
    notes: notes ?? this.notes,
    source: source ?? this.source,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'muscle_groups': muscleGroups,
    'equipment': equipment,
    'category': category.name,
    'tracking_type': trackingType.name,
    if (notes.isNotEmpty) 'notes': notes,
  };

  factory Exercise.fromJson(Map<String, dynamic> j, {String source = 'manual'}) => Exercise(
    name: (j['name'] as String).trim(),
    muscleGroups: ((j['muscle_groups'] as List?) ?? const []).map((e) => e.toString()).toList(),
    equipment: j['equipment'] as String? ?? '',
    category: ExerciseCategory.values.asNameMap()[j['category']] ?? ExerciseCategory.other,
    trackingType: TrackingType.values.asNameMap()[j['tracking_type']] ?? TrackingType.repsWeight,
    unit: j['unit'] as String? ?? (j['tracking_type'] == 'distance' ? 'km' : 'kg'),
    notes: j['notes'] as String? ?? '',
    source: source,
  );
}
