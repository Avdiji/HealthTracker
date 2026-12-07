import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/db/app_database.dart';
import '../../../services/db/kv_store.dart';
import '../../../services/storage/secure_storage_service.dart';
import '../domain/assistant_connection_entity.dart';
import '../domain/assistant_repo.dart';
import '../domain/data_access_policy_entity.dart';
import '../domain/handoff_entity.dart';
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
  Future<String?> deviceSecret() => _secure.deviceSecret();

  @override
  Future<String?> connectorToken() => _secure.connectorToken();

  @override
  Future<void> saveSecrets({String? deviceSecret, String? connectorToken}) async {
    if (deviceSecret != null) await _secure.saveDeviceSecret(deviceSecret);
    if (connectorToken != null) await _secure.saveConnectorToken(connectorToken);
  }

  @override
  Future<void> clearSecrets() => _secure.clear();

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

  @override
  Future<void> saveHandoff(Handoff h) => _db
      .into(_db.handoffs)
      .insertOnConflictUpdate(
        HandoffsCompanion.insert(
          id: h.id,
          kind: h.kind.name,
          filePath: Value(h.filePath),
          instruction: h.instruction,
          createdAt: Value(h.createdAt),
        ),
      );

  @override
  Future<Handoff?> handoff(String id) async {
    final r = await (_db.select(_db.handoffs)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (r == null) return null;
    return Handoff(
      id: r.id,
      kind: HandoffKind.values.asNameMap()[r.kind] ?? HandoffKind.import,
      filePath: r.filePath,
      instruction: r.instruction,
      createdAt: r.createdAt,
    );
  }
}

final assistantRepoProvider = Provider<AssistantRepo>(
  (ref) =>
      AssistantRepoImpl(ref.watch(appDatabaseProvider), ref.watch(kvStoreProvider), ref.watch(secureStorageProvider)),
);
