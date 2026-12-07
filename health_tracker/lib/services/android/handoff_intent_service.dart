import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../config/constants.dart';

/// How a hand-off reached Claude.
enum HandoffDelivery { direct, chooser, cancelled }

/// Sends a file plus a prefilled instruction straight to the Claude app (F-AI-08).
/// Falls back to the share sheet only when Claude can't be opened directly (e.g. not installed).
/// The instruction is also copied, because the Claude app may not prefill text sent together with a file.
final class HandoffIntentService {
  const HandoffIntentService();

  static const _channel = MethodChannel('app.healthtracker/handoff');

  Future<HandoffDelivery> share({required String instruction, String? filePath, String? mimeType}) async {
    await Clipboard.setData(ClipboardData(text: instruction));
    try {
      final ok = await _channel.invokeMethod<bool>('send', {
        'package': AppConstants.claudeAndroidPackage,
        'text': instruction,
        'path': filePath,
        'mimeType': mimeType,
      });
      if (ok ?? false) return HandoffDelivery.direct;
    } on PlatformException {
      // fall through to the share sheet
    } on MissingPluginException {
      // not on Android (tests)
    }
    final result = await SharePlus.instance.share(
      ShareParams(
        text: instruction,
        subject: 'HealthTracker',
        files: filePath == null ? null : [XFile(filePath, mimeType: mimeType)],
      ),
    );
    return result.status == ShareResultStatus.dismissed ? HandoffDelivery.cancelled : HandoffDelivery.chooser;
  }
}

final handoffIntentServiceProvider = Provider<HandoffIntentService>((ref) => const HandoffIntentService());
