import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/db/app_database.dart';
import '../../../services/db/kv_store.dart';
import '../../../services/storage/secure_storage_service.dart';
import '../domain/ai_provider_entity.dart';
import '../domain/assistant_config_entity.dart';
import '../domain/assistant_repo.dart';
import '../domain/data_access_policy_entity.dart';
import '../domain/tool_call_log_entity.dart';

final class AssistantRepoImpl implements AssistantRepo {
  const AssistantRepoImpl(this._db, this._kv, this._secure);
  final AppDatabase _db;
  final KvStore _kv;
  final SecureStorageService _secure;

  @override
  Stream<AssistantConfig> watchConfig() =>
      _kv.watch(KvKeys.assistantConfig).map((j) => j == null ? const AssistantConfig() : AssistantConfig.fromJson(j));

  @override
  Future<AssistantConfig> getConfig() async {
    final j = await _kv.read(KvKeys.assistantConfig);
    return j == null ? const AssistantConfig() : AssistantConfig.fromJson(j);
  }

  @override
  Future<void> saveConfig(AssistantConfig config) => _kv.write(KvKeys.assistantConfig, config.toJson());

  @override
  Stream<DataAccessPolicy> watchPolicy() =>
      _kv.watch(KvKeys.assistantPolicy).map((j) => j == null ? const DataAccessPolicy() : DataAccessPolicy.fromJson(j));

  @override
  Future<DataAccessPolicy> getPolicy() async {
    final j = await _kv.read(KvKeys.assistantPolicy);
    return j == null ? const DataAccessPolicy() : DataAccessPolicy.fromJson(j);
  }

  @override
  Future<void> savePolicy(DataAccessPolicy policy) => _kv.write(KvKeys.assistantPolicy, policy.toJson());

  @override
  Future<String?> apiKey(AiProvider provider) => _secure.apiKey(provider.name);

  @override
  Future<void> saveApiKey(AiProvider provider, String? key) => _secure.saveApiKey(provider.name, key);

  @override
  Stream<List<ToolCallLog>> watchLog({int limit = 200}) =>
      (_db.select(_db.toolCalls)
            ..orderBy([(t) => OrderingTerm.desc(t.at)])
            ..limit(limit))
          .watch()
          .map(
            (rows) => [
              for (final r in rows)
                ToolCallLog(
                  id: r.id,
                  at: r.at,
                  tool: r.tool,
                  kind: ToolKind.values.asNameMap()[r.kind] ?? ToolKind.read,
                  ok: r.ok,
                  bytes: r.bytes,
                  message: r.message,
                ),
            ],
          );

  @override
  Future<void> addLog(ToolCallLog e) => _db
      .into(_db.toolCalls)
      .insert(
        ToolCallsCompanion.insert(
          at: Value(e.at),
          tool: e.tool,
          kind: e.kind.name,
          ok: e.ok,
          bytes: Value(e.bytes),
          message: Value(e.message),
        ),
      );

  @override
  Future<void> clearLog() => _db.delete(_db.toolCalls).go();
}

final assistantRepoProvider = Provider<AssistantRepo>(
  (ref) =>
      AssistantRepoImpl(ref.watch(appDatabaseProvider), ref.watch(kvStoreProvider), ref.watch(secureStorageProvider)),
);
