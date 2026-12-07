/// When the relay connection is kept open (F-AI-05).
enum ConnectionMode {
  appOpen('Only while the app is open'),
  always('Always (background)');

  const ConnectionMode(this.label);
  final String label;
}

enum ConnectionStatus { notPaired, off, connecting, connected, offline, error }

/// Non-secret part of the Claude connection. Secrets live in secure storage.
final class AssistantConfig {
  const AssistantConfig({
    this.relayUrl,
    this.deviceId,
    this.enabled = false,
    this.mode = ConnectionMode.appOpen,
    this.lastCallAt,
    this.lastTool,
    this.privacyAccepted = false,
    this.setupDone = false,
  });

  /// e.g. https://health-relay.you.workers.dev
  final String? relayUrl;
  final String? deviceId;

  /// "Connect to Claude" toggle.
  final bool enabled;
  final ConnectionMode mode;
  final DateTime? lastCallAt;
  final String? lastTool;

  /// The privacy notice was shown and accepted (F-AI-11).
  final bool privacyAccepted;
  final bool setupDone;

  bool get isPaired => relayUrl != null && deviceId != null;

  AssistantConfig copyWith({
    String? relayUrl,
    String? deviceId,
    bool? enabled,
    ConnectionMode? mode,
    DateTime? lastCallAt,
    String? lastTool,
    bool? privacyAccepted,
    bool? setupDone,
  }) => AssistantConfig(
    relayUrl: relayUrl ?? this.relayUrl,
    deviceId: deviceId ?? this.deviceId,
    enabled: enabled ?? this.enabled,
    mode: mode ?? this.mode,
    lastCallAt: lastCallAt ?? this.lastCallAt,
    lastTool: lastTool ?? this.lastTool,
    privacyAccepted: privacyAccepted ?? this.privacyAccepted,
    setupDone: setupDone ?? this.setupDone,
  );

  Map<String, dynamic> toJson() => {
    'relay_url': relayUrl,
    'device_id': deviceId,
    'enabled': enabled,
    'mode': mode.name,
    'last_call_at': lastCallAt?.toIso8601String(),
    'last_tool': lastTool,
    'privacy_accepted': privacyAccepted,
    'setup_done': setupDone,
  };

  factory AssistantConfig.fromJson(Map<String, dynamic> j) => AssistantConfig(
    relayUrl: j['relay_url'] as String?,
    deviceId: j['device_id'] as String?,
    enabled: j['enabled'] as bool? ?? false,
    mode: ConnectionMode.values.asNameMap()[j['mode']] ?? ConnectionMode.appOpen,
    lastCallAt: j['last_call_at'] == null ? null : DateTime.parse(j['last_call_at'] as String),
    lastTool: j['last_tool'] as String?,
    privacyAccepted: j['privacy_accepted'] as bool? ?? false,
    setupDone: j['setup_done'] as bool? ?? false,
  );
}
