import 'package:intl/intl.dart';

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

  bool isSameDay(DateTime other) => year == other.year && month == other.month && day == other.day;
  bool get isToday => isSameDay(DateTime.now());

  int get minutesOfDay => hour * 60 + minute;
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

abstract final class DateFmt {
  static String dayLong(DateTime d) => DateFormat('EEE, d MMM').format(d);
  static String dayShort(DateTime d) => DateFormat('EEE d').format(d);
  static String dayMonth(DateTime d) => DateFormat('d MMM').format(d);

  /// "07/12/2026"
  static String full(DateTime d) => DateFormat('dd/MM/yyyy').format(d);
  static String month(DateTime d) => DateFormat('MMMM').format(d);
  static String monthShort(DateTime d) => DateFormat('MMM').format(d);
  static String time(DateTime d) => DateFormat('HH:mm').format(d);
  static String weekdayLong(int weekday) =>
      DateFormat('EEEE').format(DateTime(2024, 1, weekday)); // 2024-01-01 is a Monday
  static String weekdayShort(int weekday) => DateFormat('EEE').format(DateTime(2024, 1, weekday));
  static String weekdayLetter(int weekday) => 'MTWTFSS'[weekday - 1];

  static String minutesOfDay(int m) => '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';

  /// "14 – 20 Dec"
  static String range(DateTime a, DateTime b) =>
      a.month == b.month ? '${a.day} – ${DateFormat('d MMM').format(b)}' : '${dayMonth(a)} – ${dayMonth(b)}';

  static String relativeDays(DateTime d) {
    final days = Days.today.difference(d.dateOnly).inDays;
    return switch (days) {
      0 => 'today',
      1 => 'yesterday',
      _ => '$days days ago',
    };
  }
}
