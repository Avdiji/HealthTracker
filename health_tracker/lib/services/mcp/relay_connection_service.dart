import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../config/constants.dart';
import 'mcp_server.dart';
import 'models/json_rpc.dart';

enum RelayLinkState { disconnected, connecting, connected, failed }

/// Outgoing WebSocket from the phone to the relay (F-AI-04 / F-AI-05).
///
/// Wire format (see tools/mcp_relay/README.md):
///   relay → phone  {"type":"mcp","rid":"…","token":"…","message":{JSON-RPC}}
///   phone → relay  {"type":"mcp_result","rid":"…","message":{JSON-RPC}|null}
///   phone → relay  {"type":"ping"}   relay → phone {"type":"pong"}
final class RelayConnectionService {
  RelayConnectionService({required this.server, required this.connectorToken, this.onRequest});

  final McpServer server;

  /// Reads the current connector token (it can be rotated while connected).
  final Future<String?> Function() connectorToken;

  /// Called for every forwarded MCP request (method name), e.g. to update "last call".
  final void Function(String method)? onRequest;

  final _state = StreamController<RelayLinkState>.broadcast();
  Stream<RelayLinkState> get states => _state.stream;
  RelayLinkState _current = RelayLinkState.disconnected;
  RelayLinkState get state => _current;
  String? lastError;

  WebSocketChannel? _ch;
  StreamSubscription<dynamic>? _sub;
  Timer? _heartbeat;
  Timer? _retry;
  int _attempt = 0;
  bool _wanted = false;
  Uri? _uri;
  String? _secret;

  void _set(RelayLinkState s) {
    _current = s;
    _state.add(s);
  }

  /// Opens the connection and keeps it open (reconnects with backoff) until [disconnect].
  Future<void> connect({required String relayUrl, required String deviceId, required String deviceSecret}) async {
    final base = Uri.parse(relayUrl);
    _uri = base.replace(scheme: base.scheme == 'http' ? 'ws' : 'wss', path: '/device/$deviceId');
    _secret = deviceSecret;
    _wanted = true;
    _attempt = 0;
    await _open();
  }

  Future<void> _open() async {
    if (!_wanted || _uri == null) return;
    await _close();
    _set(RelayLinkState.connecting);
    try {
      final ch = IOWebSocketChannel.connect(
        _uri!,
        headers: {'Authorization': 'Bearer $_secret'},
        pingInterval: const Duration(seconds: 20),
        connectTimeout: const Duration(seconds: 10),
      );
      await ch.ready;
      _ch = ch;
      _attempt = 0;
      lastError = null;
      _set(RelayLinkState.connected);
      _sub = ch.stream.listen(_onData, onDone: _onClosed, onError: (Object e) => _onClosed(e));
      _heartbeat = Timer.periodic(AppConstants.relayHeartbeat, (_) => _send({'type': 'ping'}));
    } catch (e) {
      lastError = '$e';
      _scheduleRetry();
    }
  }

  void _onClosed([Object? error]) {
    if (error != null) lastError = '$error';
    final code = _ch?.closeCode;
    if (code == 4401) lastError = 'The relay rejected this phone. Pair again.';
    _heartbeat?.cancel();
    _ch = null;
    if (_wanted && code != 4401) {
      _scheduleRetry();
    } else {
      _set(code == 4401 ? RelayLinkState.failed : RelayLinkState.disconnected);
    }
  }

  void _scheduleRetry() {
    if (!_wanted) return;
    _set(RelayLinkState.connecting);
    final seconds = min(AppConstants.relayMaxBackoff.inSeconds, pow(2, _attempt).toInt());
    _attempt++;
    _retry?.cancel();
    _retry = Timer(Duration(seconds: seconds + Random().nextInt(2)), _open);
  }

  /// Reconnect now, e.g. after the network came back.
  void kick() {
    if (_wanted && _current != RelayLinkState.connected) {
      _attempt = 0;
      _open();
    }
  }

  Future<void> _onData(dynamic data) async {
    Map<String, dynamic> msg;
    try {
      msg = (jsonDecode(data as String) as Map).cast<String, dynamic>();
    } catch (_) {
      return;
    }
    if (msg['type'] != 'mcp') return; // pong, hello, …
    final rid = msg['rid'];
    final payload = msg['message'];
    final expected = await connectorToken();
    if (expected == null || !_constantTimeEquals(expected, msg['token'] as String? ?? '')) {
      final id = payload is Map ? payload['id'] : null;
      _send({
        'type': 'mcp_result',
        'rid': rid,
        'message': JsonRpc.error(
          id,
          JsonRpc.unauthorized,
          'This connector URL was revoked. Copy the new one from HealthTracker.',
        ),
      });
      return;
    }
    if (payload is Map && payload['method'] is String) onRequest?.call(payload['method'] as String);
    final response = await server.handle(payload);
    _send({'type': 'mcp_result', 'rid': rid, 'message': response});
  }

  void _send(Map<String, dynamic> m) {
    try {
      _ch?.sink.add(jsonEncode(m));
    } catch (_) {}
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var r = 0;
    for (var i = 0; i < a.length; i++) {
      r |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return r == 0;
  }

  Future<void> _close() async {
    _heartbeat?.cancel();
    await _sub?.cancel();
    _sub = null;
    await _ch?.sink.close();
    _ch = null;
  }

  Future<void> disconnect() async {
    _wanted = false;
    _retry?.cancel();
    await _close();
    _set(RelayLinkState.disconnected);
  }

  Future<void> dispose() async {
    await disconnect();
    await _state.close();
  }
}
