import 'backup_entity.dart';
import 'backup_repo.dart';

final class ExportBackupUseCase {
  const ExportBackupUseCase(this._repo);
  final BackupRepo _repo;

  /// Returns the file name and the JSON content.
  Future<(String, String)> call() async {
    final json = await _repo.exportJson();
    final d = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return ('healthtracker-${d.year}-${two(d.month)}-${two(d.day)}.json', json);
  }
}

final class PreviewBackupUseCase {
  const PreviewBackupUseCase(this._repo);
  final BackupRepo _repo;
  BackupPreview call(String json) => _repo.preview(json);
}

final class ImportBackupUseCase {
  const ImportBackupUseCase(this._repo);
  final BackupRepo _repo;
  Future<int> call(String json, BackupImportMode mode) => _repo.importJson(json, mode);
}
