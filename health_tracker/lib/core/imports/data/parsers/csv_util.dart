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
    if (all.length < 2) throw const ImportException('The CSV file has no data rows.', code: ErrorCode.csvEmpty);
    return CsvTable._([for (final h in all.first) _norm(h.toString())], all.skip(1).toList());
  }

  final List<String> header;
  final List<List<dynamic>> rows;

  /// "Übung (Name)" → "ubung_name"
  static String _norm(String h) => _plain(h).replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_|_$'), '');

  static const _accents = {
    'a': 'àáâä', 'c': 'ç', 'e': 'èéêë', 'i': 'ìíîï', 'n': 'ñ', 'o': 'òóôö', 'u': 'ùúûü', 'oe': 'œ', //
  };

  /// Lower case without accents.
  static String _plain(String s) =>
      _accents.entries.fold(s.trim().toLowerCase(), (t, e) => t.replaceAll(RegExp('[${e.value}]'), e.key));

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
    return double.tryParse(s.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.'));
  }

  // Dates are read the same in every app language: the file decides.
  static final _formats = [
    for (final pattern in ['dd.MM.yyyy HH:mm', 'dd.MM.yyyy', 'dd/MM/yyyy HH:mm', 'dd/MM/yyyy', 'MM/dd/yyyy'])
      DateFormat(pattern, 'en_US'),
  ];

  /// "7 Dec 2026, 18:05", "7. Dezember 2026 18:05", "1er déc. 2026 à 18:05" or "7 de diciembre de 2026"; without accents.
  static final _named = RegExp(
    r'^(\d{1,2})(?:\.|er)? (?:de )?([a-z]{3,})\.?,? (?:de )?(\d{4})(?:,? (?:a )?(\d{1,2}):(\d{2}))?$',
  );
  static const _months = {
    'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'mai': 5, 'jun': 6, //
    'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'okt': 10, 'nov': 11, 'dec': 12, 'dez': 12,
    'fev': 2, 'avr': 4, 'juin': 6, 'juil': 7, 'aou': 8, // French
    'ene': 1, 'abr': 4, 'ago': 8, 'dic': 12, // Spanish
    'gen': 1, 'mag': 5, 'giu': 6, 'lug': 7, 'set': 9, 'ott': 10, // Italian
  };

  static DateTime? date(List<dynamic> row, int i) {
    final s = str(row, i);
    if (s == null) return null;
    final iso = DateTime.tryParse(s);
    if (iso != null) return iso;
    final m = _named.firstMatch(_plain(s));
    final name = m?[2] ?? '';
    // French needs four letters to tell "juin" from "juillet".
    final month = name.length < 3
        ? null
        : _months[name.length < 4 ? name : name.substring(0, 4)] ?? _months[name.substring(0, 3)];
    if (m != null && month != null) {
      return DateTime(int.parse(m[3]!), month, int.parse(m[1]!), int.parse(m[4] ?? '0'), int.parse(m[5] ?? '0'));
    }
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
