import 'macros.dart';

export 'macros.dart';

enum Meal {
  breakfast('Breakfast', 7 * 60 + 30),
  lunch('Lunch', 12 * 60 + 30),
  dinner('Dinner', 19 * 60),
  snack('Snack', 15 * 60 + 30);

  const Meal(this.label, this.defaultMinutes);
  final String label;

  /// Default time of day used when no time is given.
  final int defaultMinutes;

  /// Order in the day timeline: breakfast, lunch, snack, dinner.
  int get dayOrder => switch (this) {
    Meal.breakfast => 0,
    Meal.lunch => 1,
    Meal.snack => 2,
    Meal.dinner => 3,
  };

  /// The meal that fits a time of day best.
  static Meal forTime(DateTime t) {
    final m = t.hour * 60 + t.minute;
    if (m < 10 * 60 + 30) return Meal.breakfast;
    if (m < 14 * 60 + 30) return Meal.lunch;
    if (m < 17 * 60 + 30) return Meal.snack;
    return Meal.dinner;
  }
}

/// `claude` is only read from entries logged before schema 4 (now `ai`); `food`, `dish` and `quick` from before schema 3.
enum LogSource { manual, saved, scan, ai, import, claude, food, dish, quick }

/// One thing eaten (F-NU-01). Stands alone: it keeps its own values and links to nothing.
final class FoodLogEntry {
  const FoodLogEntry({
    this.id,
    required this.day,
    required this.loggedAt,
    required this.meal,
    required this.name,
    this.grams,
    this.servings,
    required this.macros,
    this.source = LogSource.manual,
    this.note = '',
    this.groupTitle,
  });

  final int? id;

  /// Local calendar day at midnight.
  final DateTime day;
  final DateTime loggedAt;
  final Meal meal;
  final String name;
  final double? grams;
  final double? servings;
  final Macros macros;
  final LogSource source;
  final String note;
  final String? groupTitle;

  String get amountLabel {
    if (servings != null) return '${_trim(servings!)} serving${servings == 1 ? '' : 's'}';
    if (grams != null) return '${grams!.round()} g';
    return '';
  }

  static String _trim(double v) => v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

  FoodLogEntry copyWith({
    Meal? meal,
    double? grams,
    double? servings,
    Macros? macros,
    String? name,
    String? note,
    DateTime? loggedAt,
  }) => FoodLogEntry(
    id: id,
    day: day,
    loggedAt: loggedAt ?? this.loggedAt,
    meal: meal ?? this.meal,
    name: name ?? this.name,
    grams: grams ?? this.grams,
    servings: servings ?? this.servings,
    macros: macros ?? this.macros,
    source: source,
    note: note ?? this.note,
    groupTitle: groupTitle,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'day': day.toIso8601String().substring(0, 10),
    'time': loggedAt.toIso8601String().substring(11, 16),
    'meal': meal.name,
    'name': name,
    if (groupTitle != null) 'meal_title': groupTitle,
    if (grams != null) 'grams': grams,
    if (servings != null) 'servings': servings,
    ...macros.toJson(),
    'source': source.name,
    if (note.isNotEmpty) 'note': note,
  };
}

/// Manual activity outside workouts (F-NU-04).
final class ActivityEntry {
  const ActivityEntry({this.id, required this.day, required this.name, required this.kcal});
  final int? id;
  final DateTime day;
  final String name;
  final double kcal;

  Map<String, dynamic> toJson() => {
    'id': id,
    'day': day.toIso8601String().substring(0, 10),
    'name': name,
    'kcal': kcal,
  };
}
