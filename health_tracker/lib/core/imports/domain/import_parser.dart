import 'import_kind.dart';

/// A parser for one structured format. Pure Dart.
abstract interface class ImportParser {
  bool canParse(ImportSource source);

  /// Throws `ImportException` with a readable message when the content is not usable.
  ParsedImport parse(ImportSource source);
}
