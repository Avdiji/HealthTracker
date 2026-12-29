import '../../../../utils/exceptions/app_exception.dart';
import '../../../approvals/domain/proposal_entity.dart';
import '../../domain/import_kind.dart';
import '../../domain/import_parser.dart';
import 'csv_util.dart';

/// Weight and measurements by date, e.g. from a scale app export.
final class BodyCsvParser implements ImportParser {
  const BodyCsvParser();

  static const _date = ['date', 'datum', 'fecha', 'data', 'day', 'time'];
  static const _cols = {
    'weight_kg': ['weight_kg', 'weight', 'gewicht', 'poids', 'peso', 'body_weight'],
    'waist_cm': ['waist_cm', 'waist', 'taille', 'tour_de_taille', 'cintura', 'vita'],
    'chest_cm': ['chest_cm', 'chest', 'brust', 'poitrine', 'tour_de_poitrine', 'pecho', 'torace', 'petto'],
    'arm_cm': ['arm_cm', 'arm', 'arms', 'bras', 'brazo', 'braccio'],
    'hips_cm': ['hips_cm', 'hips', 'hip', 'hufte', 'hanches', 'tour_de_hanches', 'cadera', 'caderas', 'fianchi'],
  };

  @override
  bool canParse(ImportSource s) {
    if (s.extension != 'csv' || s.text == null) return false;
    try {
      final t = CsvTable.parse(s.text!);
      return t.has(_date) && _cols.values.any(t.has) && !t.has(const ['exercise', 'exercise_name', 'exercise_title']);
    } on Object {
      return false;
    }
  }

  @override
  ParsedImport parse(ImportSource s) {
    final t = CsvTable.parse(s.text!);
    final cDate = t.col(_date);
    final idx = {for (final e in _cols.entries) e.key: t.col(e.value)};
    final byDay = <String, Map<String, dynamic>>{};
    for (final row in t.rows) {
      final d = CsvTable.date(row, cDate);
      if (d == null) continue;
      final key = d.toIso8601String().substring(0, 10);
      final m = byDay.putIfAbsent(key, () => {'date': key});
      for (final e in idx.entries) {
        final v = CsvTable.num(row, e.value);
        if (v != null && v > 0) m[e.key] = v;
      }
    }
    byDay.removeWhere((_, m) => m.length == 1);
    if (byDay.isEmpty) {
      throw const ImportException('No dated weight or measurement values found.', code: ErrorCode.csvNoBodyValues);
    }
    final entries = byDay.values.toList()..sort((a, b) => (a['date'] as String).compareTo(b['date'] as String));
    return ParsedImport(kind: ProposalKind.bodyEntry, payload: {'entries': entries}, format: 'CSV');
  }
}
