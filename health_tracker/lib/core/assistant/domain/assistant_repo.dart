import 'ai_provider_entity.dart';
import 'assistant_config_entity.dart';
import 'data_access_policy_entity.dart';
import 'tool_call_log_entity.dart';

abstract interface class AssistantRepo {
  Stream<AssistantConfig> watchConfig();
  Future<AssistantConfig> getConfig();
  Future<void> saveConfig(AssistantConfig config);

  Future<String?> apiKey(AiProvider provider);

  /// Null deletes the key.
  Future<void> saveApiKey(AiProvider provider, String? key);

  Stream<DataAccessPolicy> watchPolicy();
  Future<DataAccessPolicy> getPolicy();
  Future<void> savePolicy(DataAccessPolicy policy);

  Stream<List<ToolCallLog>> watchLog({int limit = 200});
  Future<void> addLog(ToolCallLog entry);
  Future<void> clearLog();
}
