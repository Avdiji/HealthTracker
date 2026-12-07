import 'package:csv/csv.dart';
import 'package:intl/intl.dart';

import '../../../../utils/exceptions/app_exception.dart';

/// CSV table with case-insensitive header lookup by aliases.
final class CsvTable {
  CsvTable._(this.header, this.rows);

  factory CsvTable.parse(String text) {
    final clean = text.startsWith('﻿') ? text.substring(1) : text;
    final delimiter = _guessDelimiter(clean);
    final all = CsvDecoder(fieldDelimiter: delimiter)
        .convert(clean.replaceAll('\r\n', '\n'))
        .where((r) => r.any((c) => c.toString().trim().isNotEmpty))
        .toList();
    if (all.length < 2) throw const ImportException('The CSV file has no data rows.');
    return CsvTable._([for (final h in all.first) _norm(h.toString())], all.skip(1).toList());
  }

  final List<String> header;
  final List<List<dynamic>> rows;

  static String _norm(String h) =>
      h.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_|_$'), '');

  static String _guessDelimiter(String text) {
    final first = text.split('\n').first;
    final counts = {
      for (final d in [',', ';', '\t']) d: d.allMatches(first).length,
    };
    return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }

  /// Index of the first header matching one of [aliases], or -1.
  int col(List<String> aliases) {
    for (final a in aliases) {
      final i = header.indexOf(a);
      if (i >= 0) return i;
    }
    return -1;
  }

  bool has(List<String> aliases) => col(aliases) >= 0;

  static String? str(List<dynamic> row, int i) {
    if (i < 0 || i >= row.length) return null;
    final s = row[i].toString().trim();
    return s.isEmpty ? null : s;
  }

  /// Numbers with "," or "." as decimal separator.
  static double? num(List<dynamic> row, int i) {
    final s = str(row, i);
    if (s == null) return null;
    return double.tryParse(s.replaceAll(' ', '').replaceAll(',', '.'));
  }

  static final _formats = [
    DateFormat('d MMM yyyy, HH:mm'),
    DateFormat('d MMM yyyy HH:mm'),
    DateFormat('dd.MM.yyyy HH:mm'),
    DateFormat('dd.MM.yyyy'),
    DateFormat('dd/MM/yyyy HH:mm'),
    DateFormat('dd/MM/yyyy'),
    DateFormat('MM/dd/yyyy'),
  ];

  static DateTime? date(List<dynamic> row, int i) {
    final s = str(row, i);
    if (s == null) return null;
    final iso = DateTime.tryParse(s);
    if (iso != null) return iso;
    for (final f in _formats) {
      try {
        return f.parseStrict(s);
      } on FormatException {
        continue;
      }
    }
    return null;
  }
}
