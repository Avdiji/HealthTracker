enum ToolKind { system, read, proposal }

/// One entry of the local activity log (F-AI-10).
final class ToolCallLog {
  const ToolCallLog({
    this.id,
    required this.at,
    required this.tool,
    required this.kind,
    required this.ok,
    this.bytes = 0,
    this.message = '',
  });
  final int? id;
  final DateTime at;
  final String tool;
  final ToolKind kind;
  final bool ok;
  final int bytes;
  final String message;
}
