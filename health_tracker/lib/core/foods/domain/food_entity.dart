import 'dart:convert';

/// A portion size of a food, e.g. "1 cup · 150 g".
final class Serving {
  const Serving(this.label, this.grams);
  final String label;
  final double grams;

  Map<String, dynamic> toJson() => {'label': label, 'grams': grams};
  factory Serving.fromJson(Map<String, dynamic> j) => Serving(j['label'] as String, (j['grams'] as num).toDouble());
}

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

  Map<String, dynamic> toJson() => {
    'kcal': double.parse(kcal.toStringAsFixed(1)),
    'protein_g': double.parse(protein.toStringAsFixed(1)),
    'carbs_g': double.parse(carbs.toStringAsFixed(1)),
    'fat_g': double.parse(fat.toStringAsFixed(1)),
  };

  static Macros sumOf(Iterable<Macros> all) => all.fold(zero, (a, b) => a + b);
}

/// `seed` is no longer created (the app starts empty) but stays readable for older backups.
enum FoodSource { manual, off, claude, import, seed }

/// Food item with macros per 100 g (F-NU-08).
final class Food {
  const Food({
    this.id,
    required this.name,
    this.brand = '',
    required this.kcal100,
    this.protein100 = 0,
    this.carbs100 = 0,
    this.fat100 = 0,
    this.servings = const [],
    this.barcode,
    this.source = FoodSource.manual,
    this.favorite = false,
    this.lastUsedAt,
  });

  final int? id;
  final String name;
  final String brand;
  final double kcal100;
  final double protein100;
  final double carbs100;
  final double fat100;
  final List<Serving> servings;
  final String? barcode;
  final FoodSource source;
  final bool favorite;
  final DateTime? lastUsedAt;

  Macros get per100 => Macros(kcal: kcal100, protein: protein100, carbs: carbs100, fat: fat100);
  Macros forGrams(double grams) => per100.scale(grams / 100);

  /// Default portion: the first serving or 100 g.
  double get defaultGrams => servings.isEmpty ? 100 : servings.first.grams;

  String get displayName => brand.isEmpty ? name : '$name · $brand';

  Food copyWith({
    int? id,
    String? name,
    String? brand,
    double? kcal100,
    double? protein100,
    double? carbs100,
    double? fat100,
    List<Serving>? servings,
    String? barcode,
    FoodSource? source,
    bool? favorite,
  }) => Food(
    id: id ?? this.id,
    name: name ?? this.name,
    brand: brand ?? this.brand,
    kcal100: kcal100 ?? this.kcal100,
    protein100: protein100 ?? this.protein100,
    carbs100: carbs100 ?? this.carbs100,
    fat100: fat100 ?? this.fat100,
    servings: servings ?? this.servings,
    barcode: barcode ?? this.barcode,
    source: source ?? this.source,
    favorite: favorite ?? this.favorite,
    lastUsedAt: lastUsedAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    if (brand.isNotEmpty) 'brand': brand,
    'kcal_per_100g': kcal100,
    'protein_per_100g': protein100,
    'carbs_per_100g': carbs100,
    'fat_per_100g': fat100,
    if (servings.isNotEmpty) 'servings': servings.map((s) => s.toJson()).toList(),
    if (barcode != null) 'barcode': barcode,
    'source': source.name,
  };

  static String encodeServings(List<Serving> s) => jsonEncode(s.map((e) => e.toJson()).toList());
  static List<Serving> decodeServings(String s) =>
      (jsonDecode(s) as List).map((e) => Serving.fromJson((e as Map).cast<String, dynamic>())).toList();
}
