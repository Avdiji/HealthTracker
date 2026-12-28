/// App-wide constants.
abstract final class AppConstants {
  static const appName = 'HealthTracker';

  /// Version of the JSON backup format (F-DS-02 / F-DS-03).
  static const backupSchemaVersion = 1;

  /// Defaults.
  static const proteinPerKgCut = 2.0;
  static const proteinPerKgMaintain = 1.8;
  static const proteinPerKgBulk = 1.8;
  static const fatPerKg = 0.8;
  static const kcalPerKgBodyFat = 7700.0;

  /// A day counts as "on target" when intake is within this fraction of the target.
  static const onTargetTolerance = 0.10;

  /// Open Food Facts.
  static const offBaseUrl = 'https://world.openfoodfacts.org';
  static const offUserAgent = 'HealthTracker-Android/0.1 (local-first fitness app)';
}
