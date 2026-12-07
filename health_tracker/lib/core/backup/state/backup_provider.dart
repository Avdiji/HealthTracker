import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/backup_repo_impl.dart';
import '../domain/backup_entity.dart';
import '../domain/backup_usecases.dart';

final backupInfoProvider = StreamProvider<BackupInfo>((ref) => ref.watch(backupRepoProvider).watchInfo());
final exportBackupProvider = Provider((ref) => ExportBackupUseCase(ref.watch(backupRepoProvider)));
final previewBackupProvider = Provider((ref) => PreviewBackupUseCase(ref.watch(backupRepoProvider)));
final importBackupProvider = Provider((ref) => ImportBackupUseCase(ref.watch(backupRepoProvider)));
