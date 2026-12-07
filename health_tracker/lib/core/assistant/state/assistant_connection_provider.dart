import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/android/foreground_service.dart';
import '../../../services/mcp/mcp_server.dart';
import '../../../services/mcp/relay_connection_service.dart';
import '../data/assistant_repo_impl.dart';
import '../data/tools/tool_registry.dart';
import '../domain/assistant_connection_entity.dart';
import '../domain/assistant_usecases.dart';

final assistantConfigProvider = StreamProvider<AssistantConfig>(
  (ref) => ref.watch(assistantRepoProvider).watchConfig(),
);

/// Claude features are offered when the phone is paired and "Connect to Claude" is on (F-AI-01).
final assistantAvailableProvider = Provider<bool>((ref) {
  final c = ref.watch(assistantConfigProvider).value;
  return c != null && c.isPaired && c.enabled;
});

final updateAssistantConfigProvider = Provider((ref) => UpdateAssistantConfigUseCase(ref.watch(assistantRepoProvider)));

/// Owns the relay connection: connects, reconnects, follows the app lifecycle and the chosen mode (F-AI-05).
final class AssistantConnectionNotifier extends Notifier<ConnectionStatus> with WidgetsBindingObserver {
  RelayConnectionService? _link;
  StreamSubscription<RelayLinkState>? _linkSub;
  AssistantConfig _cfg = const AssistantConfig();
  bool _foreground = true;
  Timer? _grace;

  /// How long the connection stays up after leaving the app in "only while open" mode,
  /// so hand-offs to the Claude app still reach the phone.
  static const graceAfterLeaving = Duration(minutes: 10);

  String? get lastError => _link?.lastError;

  @override
  ConnectionStatus build() {
    WidgetsBinding.instance.addObserver(this);
    ForegroundService.listen((data) {
      if (data == 'disconnect') ref.read(updateAssistantConfigProvider)((c) => c.copyWith(enabled: false));
    });
    ref.listen(assistantConfigProvider, (_, next) {
      final cfg = next.value;
      if (cfg != null) _apply(cfg);
    }, fireImmediately: true);
    ref.onDispose(() {
      WidgetsBinding.instance.removeObserver(this);
      _grace?.cancel();
      _linkSub?.cancel();
      _link?.dispose();
    });
    return ConnectionStatus.notPaired;
  }

  RelayConnectionService _ensureLink() {
    if (_link != null) return _link!;
    final repo = ref.read(assistantRepoProvider);
    final link = RelayConnectionService(
      server: McpServer(ref.read(toolRegistryProvider)),
      connectorToken: repo.connectorToken,
      onRequest: (method) {
        if (method == 'tools/call' || method == 'initialize') {
          ref.read(updateAssistantConfigProvider)((c) => c.copyWith(lastCallAt: DateTime.now(), lastTool: method));
        }
      },
    );
    _linkSub = link.states.listen((s) {
      state = switch (s) {
        RelayLinkState.connected => ConnectionStatus.connected,
        RelayLinkState.connecting => ConnectionStatus.connecting,
        RelayLinkState.failed => ConnectionStatus.error,
        RelayLinkState.disconnected => _cfg.enabled ? ConnectionStatus.offline : ConnectionStatus.off,
      };
      _updateNotification();
    });
    return _link = link;
  }

  Future<void> _apply(AssistantConfig cfg) async {
    final modeChanged = cfg.mode != _cfg.mode;
    _cfg = cfg;
    final fg = ref.read(foregroundServiceProvider);
    if (!cfg.isPaired || !cfg.enabled) {
      await _link?.disconnect();
      await fg.stop();
      state = cfg.isPaired ? ConnectionStatus.off : ConnectionStatus.notPaired;
      return;
    }
    if (cfg.mode == ConnectionMode.always) {
      await fg.start(text: _statusText());
    } else if (modeChanged && _foreground) {
      await fg.stop();
    }
    if (_foreground || cfg.mode == ConnectionMode.always || _grace != null) await _connect();
  }

  Future<void> _connect() async {
    final link = _ensureLink();
    if (link.state == RelayLinkState.connected || link.state == RelayLinkState.connecting) return;
    final secret = await ref.read(assistantRepoProvider).deviceSecret();
    if (secret == null) {
      state = ConnectionStatus.error;
      return;
    }
    await link.connect(relayUrl: _cfg.relayUrl!, deviceId: _cfg.deviceId!, deviceSecret: secret);
  }

  /// Reconnect now (pull to refresh, network change).
  Future<void> reconnect() async {
    if (!_cfg.isPaired || !_cfg.enabled) return;
    await _link?.disconnect();
    await _connect();
  }

  String _statusText() => switch (state) {
    ConnectionStatus.connected => 'Connected to Claude',
    ConnectionStatus.connecting => 'Connecting to your relay…',
    _ => 'Claude connection waiting for network',
  };

  void _updateNotification() {
    if (_cfg.mode == ConnectionMode.always || _grace != null) ref.read(foregroundServiceProvider).update(_statusText());
  }

  @override
  // "state" would shadow Notifier.state.
  // ignore: avoid_renaming_method_parameters
  void didChangeAppLifecycleState(AppLifecycleState s) {
    final fg = ref.read(foregroundServiceProvider);
    if (s == AppLifecycleState.resumed) {
      _foreground = true;
      _grace?.cancel();
      _grace = null;
      if (_cfg.mode == ConnectionMode.appOpen) fg.stop();
      if (_cfg.isPaired && _cfg.enabled) {
        _link?.kick();
        _connect();
      }
    } else if (s == AppLifecycleState.paused) {
      _foreground = false;
      if (_cfg.mode == ConnectionMode.appOpen && _cfg.isPaired && _cfg.enabled) {
        fg.start(text: 'Reachable for Claude for 10 more minutes');
        _grace?.cancel();
        _grace = Timer(graceAfterLeaving, () async {
          _grace = null;
          if (!_foreground) {
            await _link?.disconnect();
            await fg.stop();
          }
        });
      }
    }
  }
}

final assistantConnectionProvider = NotifierProvider<AssistantConnectionNotifier, ConnectionStatus>(
  AssistantConnectionNotifier.new,
);
