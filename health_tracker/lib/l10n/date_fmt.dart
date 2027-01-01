import 'package:intl/intl.dart';

import '../utils/extensions/date_ext.dart';
import 'l10n.dart';

/// Dates as shown to the user. The patterns are part of the translations (`date…` keys).
abstract final class DateFmt {
  /// "Mon, 7 Dec"
  static String dayLong(DateTime d) => DateFormat(l10n.dateDayLong).format(d);

  /// "7 Dec"
  static String dayMonth(DateTime d) => DateFormat(l10n.dateDayMonth).format(d);

  /// "07/12/2026"
  static String full(DateTime d) => DateFormat(l10n.dateFull).format(d);

  /// "December", as a title: capitalised also where the language writes months in lower case.
  static String month(DateTime d) {
    final s = DateFormat('LLLL').format(d);
    return s[0].toUpperCase() + s.substring(1);
  }

  static String monthShort(DateTime d) => DateFormat('LLL').format(d);
  static String time(DateTime d) => d.hhmm;

  /// "M", "T", … Monday first.
  static List<String> get weekdayLetters => [
    for (var d = 1; d <= 7; d++) DateFormat('ccccc').format(DateTime(2024, 1, d)), // 2024-01-01 is a Monday
  ];

  /// "Mon", "Tue", … Monday first.
  static List<String> get weekdays => [
    for (var d = 1; d <= 7; d++) DateFormat('ccc').format(DateTime(2024, 1, d)).replaceAll('.', ''),
  ];

  /// "14 – 20 Dec"
  static String range(DateTime a, DateTime b) =>
      a.month == b.month ? l10n.dateRange('${a.day}', dayMonth(b)) : '${dayMonth(a)} – ${dayMonth(b)}';

  /// Rounded, because a day with a clock change has 23 or 25 hours.
  static String relativeDays(DateTime d) =>
      l10n.relativeDays((Days.today.difference(d.dateOnly).inHours / Duration.hoursPerDay).round());

  /// "today 14:05"
  static String relative(DateTime d) => '${relativeDays(d)} ${time(d)}';

  /// "yyyy-MM-dd" as used in payloads → "Mon, 7 Dec". Anything else is shown as it is.
  static String dayKey(Object? key) {
    final d = DateTime.tryParse('$key');
    return d == null ? '$key' : dayLong(d);
  }
}
