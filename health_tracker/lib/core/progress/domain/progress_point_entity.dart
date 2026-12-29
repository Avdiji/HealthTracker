enum ProgressMetric { max, volume, e1rm }

enum ProgressRange {
  w1('1W', 7),
  m1('1M', 30),
  m3('3M', 91),
  y1('1Y', 365),
  all('All', null);

  const ProgressRange(this.id, this.days);

  /// Name in tool calls.
  final String id;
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
