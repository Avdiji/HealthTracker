import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// Small JSON documents stored in the `key_values` table.
final class KvStore {
  const KvStore(this._db);
  final AppDatabase _db;

  Stream<Map<String, dynamic>?> watch(String key) =>
      (_db.select(_db.keyValues)..where((t) => t.key.equals(key))).watchSingleOrNull().map(_decode);

  Future<Map<String, dynamic>?> read(String key) async =>
      _decode(await (_db.select(_db.keyValues)..where((t) => t.key.equals(key))).getSingleOrNull());

  Future<void> write(String key, Map<String, dynamic> value) =>
      _db.into(_db.keyValues).insertOnConflictUpdate(KeyValuesCompanion.insert(key: key, value: jsonEncode(value)));

  Future<void> delete(String key) => (_db.delete(_db.keyValues)..where((t) => t.key.equals(key))).go();

  static Map<String, dynamic>? _decode(KvRow? row) =>
      row == null ? null : (jsonDecode(row.value) as Map).cast<String, dynamic>();
}

abstract final class KvKeys {
  static const profile = 'profile';
  static const settings = 'settings';
  static const targets = 'targets';
  static const assistantConfig = 'assistant_config';
  static const assistantPolicy = 'assistant_policy';
  static const trainingCheck = 'training_check';
  static const skippedSets = 'skipped_sets';
  static const backupInfo = 'backup_info';
}

final kvStoreProvider = Provider<KvStore>((ref) => KvStore(ref.watch(appDatabaseProvider)));
