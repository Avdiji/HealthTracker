import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/backup/json_backup_service.dart';
import '../../../services/db/kv_store.dart';
import '../domain/backup_entity.dart';
import '../domain/backup_repo.dart';

final class BackupRepoImpl implements BackupRepo {
  const BackupRepoImpl(this._service, this._kv);
  final JsonBackupService _service;
  final KvStore _kv;

  @override
  Stream<BackupInfo> watchInfo() => _kv.watch(KvKeys.backupInfo).map(BackupInfo.fromJson);

  Future<BackupInfo> _info() async => BackupInfo.fromJson(await _kv.read(KvKeys.backupInfo));

  @override
  Future<String> exportJson() async {
    final data = await _service.export();
    final i = await _info();
    await _kv.write(
      KvKeys.backupInfo,
      BackupInfo(lastExportAt: DateTime.now(), lastImportAt: i.lastImportAt, lastImportRows: i.lastImportRows).toJson(),
    );
    return const JsonEncoder.withIndent(' ').convert(data);
  }

  @override
  BackupPreview preview(String json) {
    final tables = JsonBackupService.parse(json);
    final meta = jsonDecode(json) as Map;
    return BackupPreview(
      counts: {for (final e in tables.entries) e.key: e.value.length},
      exportedAt: DateTime.tryParse(meta['exported_at'] as String? ?? ''),
    );
  }

  @override
  Future<int> importJson(String json, BackupImportMode mode) async {
    final counts = await _service.import(
      JsonBackupService.parse(json),
      mode == BackupImportMode.merge ? ImportMode.merge : ImportMode.replace,
    );
    final total = counts.values.fold(0, (a, b) => a + b);
    final i = await _info();
    await _kv.write(
      KvKeys.backupInfo,
      BackupInfo(lastExportAt: i.lastExportAt, lastImportAt: DateTime.now(), lastImportRows: total).toJson(),
    );
    return total;
  }
}

final backupRepoProvider = Provider<BackupRepo>(
  (ref) => BackupRepoImpl(ref.watch(jsonBackupServiceProvider), ref.watch(kvStoreProvider)),
);
