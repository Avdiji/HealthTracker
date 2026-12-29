enum TrackingType { repsWeight, reps, time, distance }

enum ExerciseCategory { legs, push, pull, core, cardio, other }

/// User-defined exercise (F-WO-01).
final class Exercise {
  const Exercise({
    this.id,
    required this.name,
    this.muscleGroups = const [],
    this.equipment = '',
    this.category = ExerciseCategory.other,
    this.trackingType = TrackingType.repsWeight,
    this.unit = kg,
    this.notes = '',
    this.source = 'manual',
  });

  /// Values of [unit] as stored; the user sees `unitLabel`.
  static const kg = 'kg', km = 'km';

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
    unit: j['unit'] as String? ?? (j['tracking_type'] == 'distance' ? km : kg),
    notes: j['notes'] as String? ?? '',
    source: source,
  );
}
