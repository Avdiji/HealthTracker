import 'dart:convert';

import '../../../../utils/exceptions/app_exception.dart';
import '../../../approvals/domain/proposal_entity.dart';
import '../../domain/import_kind.dart';
import '../../domain/import_parser.dart';

/// JSON in the same shape as the `propose_*` tools (plans, workouts, dishes, meal plans, logs …).
/// The kind is taken from a "kind" field or guessed from the keys.
final class JsonPayloadParser implements ImportParser {
  const JsonPayloadParser();

  @override
  bool canParse(ImportSource s) {
    if (s.extension != 'json' || s.text == null) return false;
    try {
      final j = jsonDecode(s.text!);
      return j is Map && _kind(j.cast<String, dynamic>()) != null;
    } on Object {
      return false;
    }
  }

  static ProposalKind? _kind(Map<String, dynamic> j) {
    final k = ProposalKind.values.asNameMap()[j['kind']];
    if (k != null) return k;
    if (j['sessions'] is List) return ProposalKind.sessionLog;
    if (j['days'] is List && j['name'] != null) return ProposalKind.plan;
    if (j['ingredients'] is List) return ProposalKind.dish;
    if (j['items'] is List && j['meal'] != null) return ProposalKind.mealLog;
    if (j['exercises'] is List) return j['name'] != null ? ProposalKind.workout : ProposalKind.exercises;
    if (j['entries'] is List) return ProposalKind.bodyEntry;
    if (j['kcal_per_100g'] != null) return ProposalKind.food;
    return null;
  }

  @override
  ParsedImport parse(ImportSource s) {
    final j = (jsonDecode(s.text!) as Map).cast<String, dynamic>();
    final kind = _kind(j);
    if (kind == null) throw const ImportException('Unknown JSON structure.');
    return ParsedImport(kind: kind, payload: j, label: '${kind.label} (JSON)');
  }
}
