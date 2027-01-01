extension DateExt on DateTime {
  /// Local calendar day at midnight.
  DateTime get dateOnly => DateTime(year, month, day);

  /// `yyyy-MM-dd`, used as day key in the database.
  String get dayKey =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

  /// Monday of this week.
  DateTime get weekStart => dateOnly.subtract(Duration(days: weekday - 1));
  DateTime get monthStart => DateTime(year, month);
  DateTime get nextMonthStart => DateTime(year, month + 1);
  int get daysInMonth => DateTime(year, month + 1, 0).day;

  DateTime addDays(int days) => DateTime(year, month, day + days, hour, minute, second);

  /// Calendar days from this day to [other]; rounded, because a day with a clock change has 23 or 25 hours.
  int daysUntil(DateTime other) => (other.dateOnly.difference(dateOnly).inHours / Duration.hoursPerDay).round();

  bool isSameDay(DateTime other) => year == other.year && month == other.month && day == other.day;
  bool get isToday => isSameDay(DateTime.now());

  int get minutesOfDay => hour * 60 + minute;

  /// `HH:mm`, the same in every language and used in payloads.
  String get hhmm => '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}

abstract final class Days {
  static DateTime parse(String dayKey) => DateTime.parse(dayKey);
  static DateTime get today => DateTime.now().dateOnly;

  /// Inclusive list of days from [from] to [to].
  static List<DateTime> range(DateTime from, DateTime to) {
    final out = <DateTime>[];
    for (var d = from.dateOnly; !d.isAfter(to.dateOnly); d = d.addDays(1)) {
      out.add(d);
    }
    return out;
  }
}
