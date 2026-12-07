/// JSON-RPC 2.0 helpers for the MCP server.
abstract final class JsonRpc {
  static const parseError = -32700;
  static const invalidRequest = -32600;
  static const methodNotFound = -32601;
  static const invalidParams = -32602;
  static const internalError = -32603;
  static const unauthorized = -32001;

  static Map<String, dynamic> result(Object? id, Object? result) => {'jsonrpc': '2.0', 'id': id, 'result': result};

  static Map<String, dynamic> error(Object? id, int code, String message) => {
    'jsonrpc': '2.0',
    'id': id,
    'error': {'code': code, 'message': message},
  };

  static bool isNotification(Map<String, dynamic> msg) => !msg.containsKey('id');
}

/// Result of one tool call.
final class McpToolResult {
  const McpToolResult(this.text, {this.isError = false, this.structured});
  final String text;
  final bool isError;
  final Map<String, dynamic>? structured;

  Map<String, dynamic> toJson() => {
    'content': [
      {'type': 'text', 'text': text},
    ],
    'structuredContent': ?structured,
    'isError': isError,
  };
}

/// Feature side of the MCP server: implemented by the tool registry in core/assistant.
abstract interface class McpToolProvider {
  /// Server instructions: data model and approval rule.
  String get instructions;
  Future<List<Map<String, dynamic>>> listTools();
  Future<McpToolResult> callTool(String name, Map<String, dynamic> arguments);
}
