/// Daily intake targets (F-NU-03).
final class NutritionGoal {
  const NutritionGoal({required this.kcal, required this.protein, this.carbs, this.changedAt});

  final double kcal;
  final double protein;
  final double? carbs;

  /// When these values were set. Kept by the repo; null = before it was recorded.
  final DateTime? changedAt;

  bool sameValues(NutritionGoal o) => kcal == o.kcal && protein == o.protein && carbs == o.carbs;

  Map<String, dynamic> toJson() => {
    'kcal': kcal,
    'protein_g': protein,
    'carbs_g': carbs,
    if (changedAt != null) 'changed_at': changedAt!.toIso8601String(),
  };

  factory NutritionGoal.fromJson(Map<String, dynamic> j) => NutritionGoal(
    kcal: (j['kcal'] as num).toDouble(),
    protein: (j['protein_g'] as num).toDouble(),
    carbs: (j['carbs_g'] as num?)?.toDouble(),
    changedAt: DateTime.tryParse(j['changed_at'] as String? ?? ''),
  );
}
