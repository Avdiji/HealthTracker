enum Sex { male, female }

enum ActivityLevel {
  sedentary(1.2, 'Mostly sitting', 'desk job, little walking'),
  moderate(1.55, 'Moderately active', 'on your feet some of the day'),
  very(1.725, 'Very active', 'physical job');

  const ActivityLevel(this.factor, this.label, this.hint);
  final double factor;
  final String label;
  final String hint;
}

enum GoalType {
  cut('Cut', 'Cutting'),
  maintain('Maintain', 'Maintaining'),
  bulk('Bulk', 'Bulking');

  const GoalType(this.label, this.verb);
  final String label;
  final String verb;
}

/// Profile used for BMR, burn estimates and target suggestions (F-DS-04).
final class UserProfile {
  const UserProfile({
    required this.birthDate,
    required this.sex,
    required this.heightCm,
    required this.weightKg,
    this.activity = ActivityLevel.moderate,
    this.goal = GoalType.maintain,
    this.targetWeightKg,
    this.rateKgPerWeek = 0.4,
  });

  final DateTime birthDate;
  final Sex sex;
  final double heightCm;

  /// Weight entered in the profile. The latest body entry wins when there is one.
  final double weightKg;
  final ActivityLevel activity;
  final GoalType goal;
  final double? targetWeightKg;
  final double rateKgPerWeek;

  int ageAt(DateTime now) {
    var age = now.year - birthDate.year;
    if (now.month < birthDate.month || (now.month == birthDate.month && now.day < birthDate.day)) age--;
    return age;
  }

  int get age => ageAt(DateTime.now());

  UserProfile copyWith({
    DateTime? birthDate,
    Sex? sex,
    double? heightCm,
    double? weightKg,
    ActivityLevel? activity,
    GoalType? goal,
    double? targetWeightKg,
    double? rateKgPerWeek,
  }) => UserProfile(
    birthDate: birthDate ?? this.birthDate,
    sex: sex ?? this.sex,
    heightCm: heightCm ?? this.heightCm,
    weightKg: weightKg ?? this.weightKg,
    activity: activity ?? this.activity,
    goal: goal ?? this.goal,
    targetWeightKg: targetWeightKg ?? this.targetWeightKg,
    rateKgPerWeek: rateKgPerWeek ?? this.rateKgPerWeek,
  );

  Map<String, dynamic> toJson() => {
    'birth_date': birthDate.toIso8601String().substring(0, 10),
    'sex': sex.name,
    'height_cm': heightCm,
    'weight_kg': weightKg,
    'activity': activity.name,
    'goal': goal.name,
    'target_weight_kg': targetWeightKg,
    'rate_kg_per_week': rateKgPerWeek,
  };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
    birthDate: DateTime.parse(j['birth_date'] as String),
    sex: Sex.values.byName(j['sex'] as String),
    heightCm: (j['height_cm'] as num).toDouble(),
    weightKg: (j['weight_kg'] as num).toDouble(),
    activity: ActivityLevel.values.byName(j['activity'] as String? ?? 'moderate'),
    goal: GoalType.values.byName(j['goal'] as String? ?? 'maintain'),
    targetWeightKg: (j['target_weight_kg'] as num?)?.toDouble(),
    rateKgPerWeek: (j['rate_kg_per_week'] as num?)?.toDouble() ?? 0.4,
  );
}
