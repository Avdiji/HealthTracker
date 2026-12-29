import '../../approvals/domain/proposal_entity.dart';

/// How a picked file is handled (F-IM-01 / F-IM-02).
enum ImportRoute {
  /// Full HealthTracker backup → backup import (merge | replace).
  backup,

  /// Parsed in the app → preview → saved after confirmation.
  parsed,

  /// PDF, HTML, images, unknown formats → read by the user's AI provider, result becomes a proposal.
  ai,
}

/// A file picked or shared into the app.
final class ImportSource {
  const ImportSource({required this.name, required this.path, this.text, required this.mimeType});
  final String name;
  final String? path;

  /// Decoded content for text formats (JSON / CSV); null for binary files.
  final String? text;
  final String mimeType;

  String get extension => name.contains('.') ? name.split('.').last.toLowerCase() : '';
}

/// Result of parsing: one or more payloads in the `ProposalPayloads` format, ready for preview.
final class ParsedImport {
  const ParsedImport({
    required this.kind,
    required this.payload,
    required this.format,
    this.skippedRows = 0,
    this.hasPounds = false,
  });
  final ProposalKind kind;
  final Map<String, dynamic> payload;

  /// "CSV" / "JSON"
  final String format;

  /// Rows without a date or an exercise.
  final int skippedRows;

  /// Weights are in lb and were not converted.
  final bool hasPounds;
}
