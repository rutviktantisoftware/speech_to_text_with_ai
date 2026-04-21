// core/constants/app_constants.dart
// Global constants used across the app

class AppConstants {
  AppConstants._();

  // ── Hive Boxes ───────────────────────────────────────────────
  static const String historyBox = 'speech_history';
  static const String settingsBox = 'settings';

  // ── Supported Languages ──────────────────────────────────────
  static const List<Map<String, String>> supportedLocales = [
    {'code': 'en_US', 'label': 'English (US)', 'flag': '🇺🇸'},
    {'code': 'en_IN', 'label': 'English (India)', 'flag': '🇮🇳'},
    {'code': 'hi_IN', 'label': 'Hindi', 'flag': '🇮🇳'},
    {'code': 'gu_IN', 'label': 'Gujarati', 'flag': '🇮🇳'},
  ];

  // ── Speech Settings ──────────────────────────────────────────
  /// How long silence before auto-stop (seconds)
  static const int pauseForSeconds = 3;

  /// Max listen duration before auto-stop (seconds)
  static const int listenForSeconds = 120;

  // ── UI ───────────────────────────────────────────────────────
  static const double borderRadius = 20.0;
  static const double cardPadding = 16.0;
  static const double micButtonSize = 80.0;
  static const double glowRadius = 20.0;

  // ── Export ───────────────────────────────────────────────────
  static const String exportFilePrefix = 'voicescribe_';
  static const String exportFileExt = '.txt';
}
