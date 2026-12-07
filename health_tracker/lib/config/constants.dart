/// App-wide constants.
abstract final class AppConstants {
  static const appName = 'HealthTracker';
  static const appVersion = '0.1.0';

  /// Version of the JSON backup format (F-DS-02 / F-DS-03).
  static const backupSchemaVersion = 1;

  /// MCP protocol version announced by the on-device server.
  static const mcpProtocolVersion = '2025-06-18';
  static const mcpServerName = 'healthtracker';

  /// Defaults.
  static const defaultRestSec = 120;
  static const proteinPerKgCut = 2.0;
  static const proteinPerKgMaintain = 1.8;
  static const proteinPerKgBulk = 1.8;
  static const fatPerKg = 0.8;
  static const kcalPerKgBodyFat = 7700.0;

  /// A day counts as "on target" when intake is within this fraction of the target.
  static const onTargetTolerance = 0.10;

  /// Relay connection.
  static const relayHeartbeat = Duration(seconds: 25);
  static const relayMaxBackoff = Duration(seconds: 60);

  /// Claude links used by the setup wizard and hand-off.
  static const claudeConnectorSettingsUrl = 'https://claude.ai/settings/connectors';
  static const claudeAndroidPackage = 'com.anthropic.claude';
  static const claudeHelpCustomConnectorsUrl =
      'https://support.anthropic.com/en/articles/11175166-getting-started-with-custom-connectors-using-remote-mcp';
  static const relayRepoUrl = 'https://github.com/Avdiji/HealthTracker';

  /// Open Food Facts.
  static const offBaseUrl = 'https://world.openfoodfacts.org';
  static const offUserAgent = 'HealthTracker-Android/0.1 (local-first fitness app)';
}
