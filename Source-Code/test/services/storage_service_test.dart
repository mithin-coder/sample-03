import 'package:flutter_test/flutter_test.dart';
import 'package:safedeaf_alert/models/alert_event.dart';
import 'package:safedeaf_alert/models/alert_sound.dart';
import 'package:safedeaf_alert/models/sos_settings.dart';
import 'package:safedeaf_alert/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('StorageService', () {
    test('saves and loads AppSettings', () async {
      final storage = StorageService();
      const expected = AppSettings(
        sensitivity: 0.75,
        gestureMode: SosGestureMode.shake,
        contacts: [EmergencyContact(name: 'Partner', phone: '9990001111')],
      );

      await storage.saveSettings(expected);
      final actual = await storage.loadSettings();

      expect(actual.sensitivity, 0.75);
      expect(actual.gestureMode, SosGestureMode.shake);
      expect(actual.contacts.length, 1);
      expect(actual.contacts.first.name, 'Partner');
    });

    test('saves and loads AlertEvent history', () async {
      final storage = StorageService();
      final events = [
        AlertEvent(
          id: 'e1',
          type: AlertSoundType.siren,
          timestamp: DateTime(2026, 12, 30, 12, 0),
          source: 'mic',
        ),
      ];

      await storage.saveHistory(events);
      final loaded = await storage.loadHistory();

      expect(loaded.length, 1);
      expect(loaded.first.type, AlertSoundType.siren);
      expect(loaded.first.source, 'mic');
    });
  });
}
