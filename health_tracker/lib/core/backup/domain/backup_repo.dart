import 'backup_entity.dart';

abstract interface class BackupRepo {
  Stream<BackupInfo> watchInfo();

  /// Full backup as pretty-printed JSON.
  Future<String> exportJson();
  BackupPreview preview(String json);

  /// Returns the number of imported rows.
  Future<int> importJson(String json, BackupImportMode mode);
}
