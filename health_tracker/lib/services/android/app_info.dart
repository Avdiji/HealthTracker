import 'package:flutter/services.dart';

/// Facts about the installed app, read once from Android at startup.
abstract final class AppInfo {
  static const _channel = MethodChannel('app.healthtracker/app');

  /// The installed versionName ("1.1.0"); release builds take it from the git tag.
  /// Stays "dev" where the platform can't answer (tests).
  static String version = 'dev';

  static Future<void> load() async {
    try {
      version = await _channel.invokeMethod<String>('version') ?? version;
    } on Exception catch (_) {
      // MissingPluginException / PlatformException: keep the fallback.
    }
  }
}
