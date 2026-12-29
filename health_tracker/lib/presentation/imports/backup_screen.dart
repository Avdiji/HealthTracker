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
      if (ok && mounted) context.toast(l10n.backupSaved);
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
          title: l10n.readWithAiTitle,
          message: l10n.readWithAiBody(src.name),
          confirmLabel: l10n.readFile,
        );
        if (go && mounted) {
          await askAi(
            context,
            ref,
            AiTaskKind.import,
            label: l10n.importNamed(src.name),
            filePath: _path(src),
            fileName: src.name,
            params: {'kind': src.extension.toUpperCase()},
          );
        }
    }
  });

  static String _path(ImportSource src) =>
      src.path ??
      (throw ImportException('${src.name} could not be read.', code: ErrorCode.namedFileUnreadable, args: [src.name]));

  Future<void> _importBackup(ImportSource src) async {
    final preview = ref.read(previewBackupProvider)(src.text!);
    if (!mounted) return;
    final mode = await pickOne<BackupImportMode>(
      context,
      title: preview.exportedAt == null
          ? l10n.backupUndated(l10n.rowsCount(preview.total))
          : l10n.backupFrom(DateFmt.full(preview.exportedAt!), l10n.rowsCount(preview.total)),
      values: BackupImportMode.values,
      label: (m) => m == BackupImportMode.merge ? l10n.merge : l10n.replaceEverything,
      subtitle: (m) => m == BackupImportMode.merge ? l10n.mergeSub : l10n.replaceSub,
    );
    if (mode == null || !mounted) return;
    if (mode == BackupImportMode.replace &&
        !await confirm(
          context,
          title: l10n.replaceTitle,
          message: l10n.replaceBody,
          confirmLabel: l10n.replace,
          destructive: true,
        )) {
      return;
    }
    final n = await ref.read(importBackupProvider)(src.text!, mode);
    if (mounted) context.toast(l10n.importedRows(n));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final info = ref.watch(backupInfoProvider).value;
    return CalmScaffold(
      scroll: true,
      top: TopRow(left: BackLink(l10n.navMe)),
      children: [
        ScreenTitle(l10n.backupImport),
        SubText(l10n.backupSub),
        SectionLabel(l10n.backup),
        Hairlines(
          top: 6,
          children: [
            ListRow(
              title: l10n.saveBackup,
              subtitle: info?.lastExportAt == null
                  ? l10n.neverExported
                  : l10n.lastExport(DateFmt.full(info!.lastExportAt!)),
              trailingText: '↓',
              trailingAccent: true,
              onTap: _busy ? null : () => _export(share: false),
            ),
            ListRow(
              title: l10n.shareBackup,
              subtitle: l10n.shareBackupSub,
              trailingText: '↗',
              trailingAccent: true,
              onTap: _busy ? null : () => _export(share: true),
            ),
          ],
        ),
        SectionLabel(l10n.importTitle),
        Hairlines(
          top: 6,
          children: [
            ListRow(
              title: l10n.importFile,
              subtitle: l10n.importFileSub,
              trailingText: '＋',
              trailingAccent: true,
              onTap: _busy ? null : _import,
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(l10n.importNote, style: AppText.tiny(c)),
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
