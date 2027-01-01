/// Widgets for the home screen of the phone (F-HW-*). `name` is also the name on the Android side.
enum HomeWidgetKind {
  food,
  workout,
  stats,
  month,
  muscles,

  /// Whole pages: several of the others in one widget.
  daySet,
  progressSet;

  bool get isSet => this == daySet || this == progressSet;
}

/// What a statistics widget can show; an exercise is `exercise:<id>`.
abstract final class StatKey {
  static const weight = 'weight', kcal = 'kcal', balance = 'balance', workouts = 'workouts', records = 'records';
  static String exercise(int id) => 'exercise:$id';
  static int? exerciseId(String key) => key.startsWith('exercise:') ? int.tryParse(key.substring(9)) : null;
}

/// A saved item just logged from a widget, so it can be undone there.
typedef WidgetUndo = ({int entryId, int savedId, int meal});
