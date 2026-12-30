import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/alert_event.dart';
import '../models/sos_settings.dart';

class StorageService {
  static const _settingsKey = 'safedeaf_settings_v1';
  static const _historyKey = 'safedeaf_history_v1';
  static const _maxHistory = 100;

  Future<AppSettings> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_settingsKey);
      if (raw == null || raw.isEmpty) return const AppSettings();
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AppSettings.fromJson(decoded);
      }
      if (decoded is Map) {
        return AppSettings.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      // Return defaults if stored data is unreadable.
    }
    return const AppSettings();
  }

  Future<void> saveSettings(AppSettings settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
    } catch (_) {
      // Ignore storage write failure.
    }
  }

  Future<List<AlertEvent>> loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_historyKey);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((e) => AlertEvent.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveHistory(List<AlertEvent> events) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final trimmed = events.take(_maxHistory).map((e) => e.toJson()).toList();
      await prefs.setString(_historyKey, jsonEncode(trimmed));
    } catch (_) {
      // Ignore storage write failure.
    }
  }
}
