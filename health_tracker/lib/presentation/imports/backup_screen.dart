import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/assistant/domain/ai_task_entity.dart';
import '../../core/backup/domain/backup_entity.dart';
import '../../core/backup/state/backup_provider.dart';
import '../../core/imports/domain/import_kind.dart';
import '../../core/imports/state/import_provider.dart';
import '../../services/files/file_service.dart';
import '../../utils/exceptions/app_exception.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../../utils/extensions/date_ext.dart';
import '../common/widgets/assistant_widgets.dart';
import '../common/widgets/widgets.dart';
import 'import_preview_screen.dart';

/// Backup (JSON export / import, merge | replace) and file import (F-DS-02, F-IM-*).
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() f) async {
    setState(() => _busy = true);
    try {
      await f();
    } catch (e) {
      if (mounted) context.toast(ExceptionMapper.message(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _export({required bool share}) => _run(() async {
    final (name, json) = await ref.read(exportBackupProvider)();
    if (share) {
      final f = File('${(await getTemporaryDirectory()).path}/$name');
      await f.writeAsString(json);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(f.path, mimeType: 'application/json')],
          subject: name,
        ),
      );
    } else {
      final ok = await ref.read(fileServiceProvider).saveText(name, json);
      if (ok && mounted) context.toast('Backup saved');
    }
  });

  Future<void> _import() => _run(() async {
    final src = await ref.read(fileServiceProvider).pickOne();
    if (src == null || !mounted) return;
    switch (ref.read(routeImportProvider)(src)) {
      case ImportRoute.backup:
        await _importBackup(src);
      case ImportRoute.parsed:
        final parsed = ref.read(parseImportProvider)(src);
        if (mounted) await Routes.push(context, ImportPreviewScreen(source: src, parsed: parsed));
      case ImportRoute.ai:
        if (!mounted) return;
        final go = await confirm(
          context,
          title: 'Read this file with AI?',
          message:
              '${src.name} can\'t be read directly. Your AI can turn it into a proposal you review before anything is saved.',
          confirmLabel: 'Read file',
        );
        if (go && mounted) {
          await askAi(
            context,
            ref,
            AiTaskKind.import,
            label: 'Import ${src.name}',
            filePath: _path(src),
            fileName: src.name,
            params: {'kind': src.extension.toUpperCase()},
          );
        }
    }
  });

  static String _path(ImportSource src) => src.path ?? (throw ImportException('${src.name} could not be read.'));

  Future<void> _importBackup(ImportSource src) async {
    final preview = ref.read(previewBackupProvider)(src.text!);
    if (!mounted) return;
    final mode = await pickOne<BackupImportMode>(
      context,
      title:
          'Backup from ${preview.exportedAt == null ? 'unknown date' : DateFmt.full(preview.exportedAt!)} · ${preview.total} rows',
      values: BackupImportMode.values,
      label: (m) => m == BackupImportMode.merge ? 'Merge' : 'Replace everything',
      subtitle: (m) => m == BackupImportMode.merge
          ? 'Adds what is missing, keeps your current data'
          : 'Deletes the data on this phone first',
    );
    if (mode == null || !mounted) return;
    if (mode == BackupImportMode.replace &&
        !await confirm(
          context,
          title: 'Replace all data?',
          message: 'Everything on this phone is replaced by the backup.',
          confirmLabel: 'Replace',
          destructive: true,
        )) {
      return;
    }
    final n = await ref.read(importBackupProvider)(src.text!, mode);
    if (mounted) context.toast('Imported $n rows');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final info = ref.watch(backupInfoProvider).value;
    return CalmScaffold(
      scroll: true,
      top: const TopRow(left: BackLink('Me')),
      children: [
        const ScreenTitle('Backup & import'),
        const SubText('Your data lives only on this phone. Export a backup now and then.'),
        const SectionLabel('Backup'),
        Hairlines(
          top: 6,
          children: [
            ListRow(
              title: 'Save backup file',
              subtitle: info?.lastExportAt == null ? 'Never exported' : 'Last ${DateFmt.full(info!.lastExportAt!)}',
              trailingText: '↓',
              trailingAccent: true,
              onTap: _busy ? null : () => _export(share: false),
            ),
            ListRow(
              title: 'Share backup',
              subtitle: 'To Drive, mail, another phone …',
              trailingText: '↗',
              trailingAccent: true,
              onTap: _busy ? null : () => _export(share: true),
            ),
          ],
        ),
        const SectionLabel('Import'),
        Hairlines(
          top: 6,
          children: [
            ListRow(
              title: 'Import a file',
              subtitle: 'Backup, workout log CSV (Strong, Hevy …), body CSV, workout JSON',
              trailingText: '＋',
              trailingAccent: true,
              onTap: _busy ? null : _import,
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            'PDF, web pages and photos (e.g. a routine from your coach) are read by your AI when it is set up. '
            'API keys are never part of a backup.',
            style: AppText.tiny(c),
          ),
        ),
        if (_busy)
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 1.5, color: c.accent),
              ),
            ),
          ),
      ],
    );
  }
}
