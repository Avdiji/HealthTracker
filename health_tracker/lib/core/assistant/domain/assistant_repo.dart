import 'assistant_connection_entity.dart';
import 'data_access_policy_entity.dart';
import 'handoff_entity.dart';
import 'tool_call_log_entity.dart';

abstract interface class AssistantRepo {
  Stream<AssistantConfig> watchConfig();
  Future<AssistantConfig> getConfig();
  Future<void> saveConfig(AssistantConfig config);

  Stream<DataAccessPolicy> watchPolicy();
  Future<DataAccessPolicy> getPolicy();
  Future<void> savePolicy(DataAccessPolicy policy);

  Future<String?> deviceSecret();
  Future<String?> connectorToken();
  Future<void> saveSecrets({String? deviceSecret, String? connectorToken});
  Future<void> clearSecrets();

  Stream<List<ToolCallLog>> watchLog({int limit = 200});
  Future<void> addLog(ToolCallLog entry);
  Future<void> clearLog();

  Future<void> saveHandoff(Handoff h);
  Future<Handoff?> handoff(String id);
}

/// Talks to the user's relay over HTTP (pairing, health check).
abstract interface class RelayClient {
  /// Returns the round-trip time when the relay answers its health check.
  Future<Duration> ping(String relayUrl);

  /// Registers this phone; returns (deviceId, deviceSecret).
  Future<(String, String)> pair(String relayUrl, {String? pairKey});
}
