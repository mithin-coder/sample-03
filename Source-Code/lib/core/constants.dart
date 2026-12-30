/// App-wide constants and defaults for SafeDeaf Alert.
abstract final class AppConstants {
  static const String appName = 'SafeDeaf Alert';
  static const String appVersion = '1.0.0';

  static const String settingsStorageKey = 'safedeaf_settings_v1';
  static const String historyStorageKey = 'safedeaf_history_v1';
  static const int maxHistoryEntries = 100;

  static const double defaultSensitivity = 0.65;
  static const double minSensitivity = 0.2;
  static const double maxSensitivity = 0.95;

  static const int sosCountdownSeconds = 3;
  static const String defaultSosMessage =
      'EMERGENCY! I am deaf and need urgent help. Please check on me immediately.';
}
