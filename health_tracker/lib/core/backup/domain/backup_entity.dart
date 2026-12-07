/// Last export / import, shown on the backup screen.
final class BackupInfo {
  const BackupInfo({this.lastExportAt, this.lastImportAt, this.lastImportRows});
  final DateTime? lastExportAt;
  final DateTime? lastImportAt;
  final int? lastImportRows;

  Map<String, dynamic> toJson() => {
    'last_export_at': lastExportAt?.toIso8601String(),
    'last_import_at': lastImportAt?.toIso8601String(),
    'last_import_rows': lastImportRows,
  };

  factory BackupInfo.fromJson(Map<String, dynamic>? j) => BackupInfo(
    lastExportAt: j?['last_export_at'] == null ? null : DateTime.parse(j!['last_export_at'] as String),
    lastImportAt: j?['last_import_at'] == null ? null : DateTime.parse(j!['last_import_at'] as String),
    lastImportRows: j?['last_import_rows'] as int?,
  );
}

enum BackupImportMode { merge, replace }

/// What a backup file contains, before importing.
final class BackupPreview {
  const BackupPreview({required this.counts, required this.exportedAt});
  final Map<String, int> counts;
  final DateTime? exportedAt;
  int get total => counts.values.fold(0, (a, b) => a + b);
}
