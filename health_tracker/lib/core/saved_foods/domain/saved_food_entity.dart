import '../../nutrition/domain/macros.dart';

/// Where a saved item came from. Only the user saves items; `ai` marks one saved while approving a proposal (`claude` before schema 4).
enum SavedFoodSource { manual, off, ai, import, claude }

/// Something the user chose to keep for later (F-NU-08). One flat list: no foods vs dishes, no ingredients.
/// Logging it copies the values into a new, independent log entry.
final class SavedFood {
  const SavedFood({
    this.id,
    required this.name,
    this.grams,
    required this.macros,
    this.note = '',
    this.barcode,
    this.source = SavedFoodSource.manual,
    this.favorite = false,
    this.lastUsedAt,
  });

  final int? id;
  final String name;

  /// Portion the [macros] are for; null when unknown (e.g. "1 plate").
  final double? grams;

  /// Totals for one portion.
  final Macros macros;
  final String note;
  final String? barcode;
  final SavedFoodSource source;
  final bool favorite;
  final DateTime? lastUsedAt;

  /// Macros per 100 g, when the portion weight is known.
  Macros? get per100 => grams == null || grams! <= 0 ? null : macros.scale(100 / grams!);

  SavedFood copyWith({
    int? id,
    String? name,
    double? grams,
    bool clearGrams = false,
    Macros? macros,
    String? note,
    String? barcode,
    SavedFoodSource? source,
    bool? favorite,
  }) => SavedFood(
    id: id ?? this.id,
    name: name ?? this.name,
    grams: clearGrams ? null : grams ?? this.grams,
    macros: macros ?? this.macros,
    note: note ?? this.note,
    barcode: barcode ?? this.barcode,
    source: source ?? this.source,
    favorite: favorite ?? this.favorite,
    lastUsedAt: lastUsedAt,
  );
}
