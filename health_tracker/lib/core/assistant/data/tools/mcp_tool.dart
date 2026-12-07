import '../../domain/data_access_policy_entity.dart';
import '../../domain/tool_call_log_entity.dart';

/// One MCP tool: a thin adapter onto feature use cases. No business logic here.
final class McpTool {
  const McpTool({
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

  Map<String, dynamic> describe() => {
    'name': name,
    'title': title,
    'description': description,
    'inputSchema': inputSchema,
    'annotations': {'readOnlyHint': kind != ToolKind.proposal, 'destructiveHint': false, 'openWorldHint': false},
  };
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
