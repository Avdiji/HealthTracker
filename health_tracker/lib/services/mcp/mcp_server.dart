import '../../config/constants.dart';
import '../android/app_info.dart';
import 'models/json_rpc.dart';

/// Minimal MCP server: JSON-RPC 2.0 dispatch of `initialize`, `ping`, `tools/list` and `tools/call` (F-AI-03).
/// Transport-agnostic; the relay connection feeds it messages.
final class McpServer {
  McpServer(this._tools);
  final McpToolProvider _tools;

  static const supportedVersions = {'2025-06-18', '2025-03-26', '2024-11-05'};

  /// Handles one message. Returns the response, or null for notifications.
  Future<Map<String, dynamic>?> handle(Object? message) async {
    if (message is! Map) return JsonRpc.error(null, JsonRpc.invalidRequest, 'Invalid request');
    final msg = message.cast<String, dynamic>();
    final id = msg['id'];
    final method = msg['method'];
    if (method is! String) return JsonRpc.error(id, JsonRpc.invalidRequest, 'Missing method');
    if (JsonRpc.isNotification(msg)) return null; // notifications/initialized, cancelled, …
    final params = (msg['params'] as Map?)?.cast<String, dynamic>() ?? const {};
    try {
      switch (method) {
        case 'initialize':
          final requested = params['protocolVersion'] as String?;
          return JsonRpc.result(id, {
            'protocolVersion': supportedVersions.contains(requested) ? requested : AppConstants.mcpProtocolVersion,
            'capabilities': {
              'tools': {'listChanged': false},
            },
            'serverInfo': {
              'name': AppConstants.mcpServerName,
              'title': AppConstants.appName,
              'version': AppInfo.version,
            },
            'instructions': _tools.instructions,
          });
        case 'ping':
          return JsonRpc.result(id, const <String, dynamic>{});
        case 'tools/list':
          return JsonRpc.result(id, {'tools': await _tools.listTools()});
        case 'tools/call':
          final name = params['name'];
          if (name is! String) return JsonRpc.error(id, JsonRpc.invalidParams, 'Missing tool name');
          final args = (params['arguments'] as Map?)?.cast<String, dynamic>() ?? const {};
          return JsonRpc.result(id, (await _tools.callTool(name, args)).toJson());
        default:
          return JsonRpc.error(id, JsonRpc.methodNotFound, 'Method not found: $method');
      }
    } catch (e) {
      return JsonRpc.error(id, JsonRpc.internalError, 'Internal error: $e');
    }
  }
}
