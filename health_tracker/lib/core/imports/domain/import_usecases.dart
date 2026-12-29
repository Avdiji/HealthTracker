import '../../../utils/exceptions/app_exception.dart';
import '../../approvals/domain/commit_result.dart';
import '../../approvals/domain/proposal_payloads.dart';
import '../../approvals/domain/proposal_repo.dart';
import 'import_kind.dart';
import 'import_parser.dart';

/// Decides how a file is handled: backup, parsed in the app, or read by the AI.
final class RouteImportUseCase {
  const RouteImportUseCase(this._parsers);
  final List<ImportParser> _parsers;

  ImportRoute call(ImportSource s) {
    final t = s.text;
    if (t != null && s.extension == 'json' && t.contains('"healthtracker-backup"')) return ImportRoute.backup;
    if (t != null && _parsers.any((p) => p.canParse(s))) return ImportRoute.parsed;
    return ImportRoute.ai;
  }
}

final class ParseImportUseCase {
  const ParseImportUseCase(this._parsers);
  final List<ImportParser> _parsers;

  ParsedImport call(ImportSource s) {
    final p = _parsers.where((p) => p.canParse(s)).firstOrNull;
    if (p == null) {
      throw const ImportException('Unsupported file format.', code: ErrorCode.importFormat);
    }
    final r = p.parse(s);
    // Same validation as AI proposals.
    return ParsedImport(
      kind: r.kind,
      payload: ProposalPayloads.normalize(r.kind, r.payload),
      format: r.format,
      skippedRows: r.skippedRows,
      hasPounds: r.hasPounds,
    );
  }
}

/// Saves a confirmed import through the same committer as approved proposals, tagged "import".
final class CommitImportUseCase {
  const CommitImportUseCase(this._committer);
  final ProposalCommitter _committer;

  Future<CommitResult> call(ParsedImport i, {required String fileName}) =>
      _committer.commit(i.kind, i.payload, source: 'import', sourceFile: fileName);
}
