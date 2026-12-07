import 'package:intl/intl.dart';

final _thousands = NumberFormat('#,##0', 'en_US');

extension NumExt on num {
  /// 2350 → "2,350"
  String get grouped => _thousands.format(round());

  /// Drops a trailing ".0": 107.5 → "107.5", 105.0 → "105".
  String get trim {
    if (this == roundToDouble()) return round().toString();
    final s = toStringAsFixed(2);
    return s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }

  /// One decimal, trailing ".0" kept: 78.4, 76.0.
  String get oneDecimal => toStringAsFixed(1);

  /// Signed with a real minus sign: −1.2 / +0.5.
  String signed([int decimals = 1]) {
    final s = abs().toStringAsFixed(decimals);
    if (this > 0) return '+$s';
    if (this < 0) return '−$s';
    return '±$s';
  }

  String get signedGrouped {
    if (this > 0) return '+${_thousands.format(round())}';
    if (this < 0) return '−${_thousands.format(round().abs())}';
    return '0';
  }

  double roundTo(double step) => (this / step).round() * step;
}

extension IterableNumExt on Iterable<num> {
  double get sum => fold<double>(0, (a, b) => a + b);
  double? get average => isEmpty ? null : sum / length;
}

/// Seconds → "1:30" / "1:02:05".
String formatDuration(int seconds) {
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = seconds % 60;
  if (h > 0) return '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  return '$m:${s.toString().padLeft(2, '0')}';
}

/// Minutes → "7h 42m" / "52 min".
String formatMinutes(int minutes) {
  if (minutes < 60) return '$minutes min';
  return '${minutes ~/ 60}h ${minutes % 60}m';
}

/// Lenient number parsing that accepts "," as decimal separator.
double? parseNum(String? s) => s == null ? null : double.tryParse(s.trim().replaceAll(',', '.'));
