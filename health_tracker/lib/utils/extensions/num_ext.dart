import 'package:intl/intl.dart';

/// Follows `Intl.defaultLocale`, which `L10n` sets.
NumberFormat get _thousands => NumberFormat('#,##0');

/// "107.5" → "107,5" where the language writes it that way.
String _localized(String s) => s.replaceFirst('.', _thousands.symbols.DECIMAL_SEP);

extension NumExt on num {
  /// 2350 → "2,350"
  String get grouped => _thousands.format(round());

  /// Drops a trailing ".0": 107.5 → "107.5" (German "107,5"), 105.0 → "105".
  String get trim => _localized(plain);

  /// Like [trim], but the same in every language: for the AI and stored texts.
  String get plain {
    if (this == roundToDouble()) return round().toString();
    final s = toStringAsFixed(2);
    return s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }

  /// Fixed decimals, trailing zeros kept: 78.4, 76.0.
  String fixed([int decimals = 1]) => _localized(toStringAsFixed(decimals));

  /// Signed with a real minus sign: −1.2 / +0.5.
  String signed([int decimals = 1]) {
    final s = abs().fixed(decimals);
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

/// Lenient number parsing that accepts "," as decimal separator and ignores spaces. In a field for [whole] numbers, "2.350" and "2,350"
/// are thousands.
double? parseNum(String? s, {bool whole = false}) {
  if (s == null) return null;
  // French groups with a (narrow) no-break space.
  final t = s.replaceAll(RegExp(r'\s'), '');
  if (whole && RegExp(r'^\d{1,3}([.,]\d{3})+$').hasMatch(t)) return double.parse(t.replaceAll(RegExp('[.,]'), ''));
  return double.tryParse(t.replaceAll(',', '.'));
}
