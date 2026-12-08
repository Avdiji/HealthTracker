/// Energy and macros of an amount of food.
final class Macros {
  const Macros({this.kcal = 0, this.protein = 0, this.carbs = 0, this.fat = 0});

  static const zero = Macros();

  final double kcal;
  final double protein;
  final double carbs;
  final double fat;

  Macros operator +(Macros o) =>
      Macros(kcal: kcal + o.kcal, protein: protein + o.protein, carbs: carbs + o.carbs, fat: fat + o.fat);

  Macros scale(double f) => Macros(kcal: kcal * f, protein: protein * f, carbs: carbs * f, fat: fat * f);

  bool get isNegative => kcal < 0 || protein < 0 || carbs < 0 || fat < 0;

  Map<String, dynamic> toJson() => {
    'kcal': double.parse(kcal.toStringAsFixed(1)),
    'protein_g': double.parse(protein.toStringAsFixed(1)),
    'carbs_g': double.parse(carbs.toStringAsFixed(1)),
    'fat_g': double.parse(fat.toStringAsFixed(1)),
  };

  static Macros sumOf(Iterable<Macros> all) => all.fold(zero, (a, b) => a + b);
}
