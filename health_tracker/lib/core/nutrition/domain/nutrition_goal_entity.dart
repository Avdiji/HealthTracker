/// Daily intake targets (F-NU-03).
final class NutritionGoal {
  const NutritionGoal({required this.kcal, required this.protein, this.carbs});

  final double kcal;
  final double protein;
  final double? carbs;

  Map<String, dynamic> toJson() => {'kcal': kcal, 'protein_g': protein, 'carbs_g': carbs};

  factory NutritionGoal.fromJson(Map<String, dynamic> j) => NutritionGoal(
    kcal: (j['kcal'] as num).toDouble(),
    protein: (j['protein_g'] as num).toDouble(),
    carbs: (j['carbs_g'] as num?)?.toDouble(),
  );
}
