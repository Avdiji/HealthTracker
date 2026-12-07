import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Shares a file plus a prefilled instruction to the Claude app (F-AI-08).
/// The instruction is also copied, because not every target accepts text together with a file.
final class HandoffIntentService {
  const HandoffIntentService();

  Future<bool> share({required String instruction, String? filePath, String? mimeType}) async {
    await Clipboard.setData(ClipboardData(text: instruction));
    final result = await SharePlus.instance.share(
      ShareParams(
        text: instruction,
        subject: 'HealthTracker',
        files: filePath == null ? null : [XFile(filePath, mimeType: mimeType)],
      ),
    );
    return result.status != ShareResultStatus.dismissed;
  }
}

final handoffIntentServiceProvider = Provider<HandoffIntentService>((ref) => const HandoffIntentService());
