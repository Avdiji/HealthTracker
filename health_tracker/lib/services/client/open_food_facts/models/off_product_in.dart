/// Product as returned by Open Food Facts (only the fields we use).
final class OffProductIn {
  const OffProductIn({
    required this.barcode,
    required this.name,
    this.brand = '',
    required this.kcal100,
    this.protein100 = 0,
    this.carbs100 = 0,
    this.fat100 = 0,
    this.servingLabel,
    this.servingGrams,
  });

  final String barcode;
  final String name;
  final String brand;
  final double kcal100;
  final double protein100;
  final double carbs100;
  final double fat100;
  final String? servingLabel;
  final double? servingGrams;

  /// Null when the product has no usable name or energy value.
  static OffProductIn? fromJson(String barcode, Map<String, dynamic> j, {String language = 'en'}) {
    if (j['status'] != 1 || j['product'] is! Map) return null;
    final p = (j['product'] as Map).cast<String, dynamic>();
    final n = (p['nutriments'] as Map?)?.cast<String, dynamic>() ?? const {};
    double? nv(String k) => switch (n[k]) {
      final num v => v.toDouble(),
      final String s => double.tryParse(s),
      _ => null,
    };
    final kcal = nv('energy-kcal_100g') ?? (nv('energy_100g') == null ? null : nv('energy_100g')! / 4.184);
    final name = [
      p['product_name_$language'],
      p['product_name'],
      p['product_name_en'],
    ].whereType<String>().map((s) => s.trim()).where((s) => s.isNotEmpty).firstOrNull;
    if (kcal == null || name == null) return null;
    final sq = switch (p['serving_quantity']) {
      final num v => v.toDouble(),
      final String s => double.tryParse(s),
      _ => null,
    };
    return OffProductIn(
      barcode: barcode,
      name: name,
      brand: ((p['brands'] as String?) ?? '').split(',').first.trim(),
      kcal100: kcal,
      protein100: nv('proteins_100g') ?? 0,
      carbs100: nv('carbohydrates_100g') ?? 0,
      fat100: nv('fat_100g') ?? 0,
      servingLabel: p['serving_size'] as String?,
      servingGrams: sq,
    );
  }
}
