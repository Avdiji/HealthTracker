enum ProgressMetric {
  max('Max'),
  volume('Volume'),
  e1rm('e1RM');

  const ProgressMetric(this.label);
  final String label;
}

enum ProgressRange {
  w1('1W', 7),
  m1('1M', 30),
  m3('3M', 91),
  y1('1Y', 365),
  all('All', null);

  const ProgressRange(this.label, this.days);
  final String label;
  final int? days;

  DateTime? from(DateTime now) => days == null ? null : DateTime(now.year, now.month, now.day - days! + 1);
}

final class ProgressPoint {
  const ProgressPoint(this.at, this.value);
  final DateTime at;
  final double value;

  Map<String, dynamic> toJson() => {
    'date': at.toIso8601String().substring(0, 10),
    'value': double.parse(value.toStringAsFixed(2)),
  };
}
