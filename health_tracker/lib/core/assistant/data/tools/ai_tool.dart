import '../../domain/ai_tools.dart';
import '../../domain/data_access_policy_entity.dart';
import '../../domain/tool_call_log_entity.dart';

/// One tool the AI can call: a thin adapter onto feature use cases. No business logic here.
final class AiTool {
  const AiTool({
    required this.name,
    required this.title,
    required this.description,
    required this.kind,
    this.category,
    this.inputSchema = const {'type': 'object', 'properties': <String, Object>{}},
    required this.run,
  });

  final String name;
  final String title;
  final String description;
  final ToolKind kind;

  /// Data category a read tool needs (F-AI-09); null = always allowed.
  final DataCategory? category;
  final Map<String, dynamic> inputSchema;

  /// Returns a JSON-serialisable result.
  final Future<Object?> Function(Map<String, dynamic> args) run;

  /// Argument the registry adds for proposal tools: the file the user attached. Never taken from the model.
  static const sourceFileArg = '_source_file';

  AiToolSpec get spec => AiToolSpec(name: name, description: description, schema: inputSchema);
}

/// Common argument helpers.
abstract final class Args {
  static DateTime? date(Map<String, dynamic> a, String key) {
    final v = a[key];
    return v == null ? null : DateTime.tryParse(v.toString());
  }

  static int? integer(Map<String, dynamic> a, String key) => switch (a[key]) {
    final num n => n.toInt(),
    final String s => int.tryParse(s),
    _ => null,
  };

  static String? str(Map<String, dynamic> a, String key) {
    final v = a[key]?.toString().trim();
    return v == null || v.isEmpty ? null : v;
  }

  static const rangeSchema = {
    'type': 'object',
    'properties': {
      'from': {'type': 'string', 'description': 'YYYY-MM-DD (inclusive)'},
      'to': {'type': 'string', 'description': 'YYYY-MM-DD (inclusive)'},
    },
  };
}
