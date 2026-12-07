import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/constants.dart';

/// Outcome of a hand-off. [detail] carries the file type or error for unsupported/failed.
final class HandoffResult {
  const HandoffResult(this.status, [this.detail]);

  final HandoffStatus status;
  final String? detail;
}

enum HandoffStatus { sent, notInstalled, unsupported, failed }

/// Sends a file plus a prefilled instruction straight to the Claude app (F-AI-08), never via the share sheet.
/// HTML is converted to plain text when Claude doesn't accept it. The instruction is also copied, because
/// Claude may not put text sent together with a file into the prompt box.
final class HandoffIntentService {
  const HandoffIntentService();

  static const _channel = MethodChannel('app.healthtracker/handoff');

  Future<HandoffResult> share({required String instruction, String? filePath, String? mimeType}) async {
    await Clipboard.setData(ClipboardData(text: instruction));
    final String? r;
    try {
      r = await _channel.invokeMethod<String>('send', {
        'package': AppConstants.claudeAndroidPackage,
        'text': instruction,
        'path': filePath,
        'mimeType': mimeType,
      });
    } on PlatformException catch (e) {
      return HandoffResult(HandoffStatus.failed, e.message);
    } on MissingPluginException {
      return const HandoffResult(HandoffStatus.failed, 'Only available on Android');
    }
    return switch (r) {
      'ok' => const HandoffResult(HandoffStatus.sent),
      'not_installed' => const HandoffResult(HandoffStatus.notInstalled),
      'missing_file' => const HandoffResult(HandoffStatus.failed, 'The file could not be read'),
      final s? when s.startsWith('unsupported:') => HandoffResult(HandoffStatus.unsupported, s.substring(12)),
      final s? when s.startsWith('failed:') => HandoffResult(HandoffStatus.failed, s.substring(7)),
      _ => HandoffResult(HandoffStatus.failed, r),
    };
  }
}

final handoffIntentServiceProvider = Provider<HandoffIntentService>((ref) => const HandoffIntentService());
