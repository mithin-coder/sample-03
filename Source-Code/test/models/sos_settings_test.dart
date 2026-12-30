import 'package:flutter_test/flutter_test.dart';
import 'package:safedeaf_alert/models/alert_sound.dart';
import 'package:safedeaf_alert/models/sos_settings.dart';

void main() {
  group('AppSettings & EmergencyContact', () {
    test('round-trips through JSON with contacts and gesture mode', () {
      const settings = AppSettings(
        enabledSounds: {AlertSoundType.alarm, AlertSoundType.babyCry},
        sensitivity: 0.8,
        vibrationEnabled: true,
        torchFlashEnabled: false,
        screenFlashEnabled: true,
        shakeSosEnabled: true,
        gestureMode: SosGestureMode.doubleTap,
        includeLocation: true,
        sosMessage: 'Please call help!',
        contacts: [EmergencyContact(name: 'Mom', phone: '+15551234567')],
      );

      final restored = AppSettings.fromJson(settings.toJson());
      expect(restored.enabledSounds, {AlertSoundType.alarm, AlertSoundType.babyCry});
      expect(restored.sensitivity, 0.8);
      expect(restored.torchFlashEnabled, isFalse);
      expect(restored.gestureMode, SosGestureMode.doubleTap);
      expect(restored.sosMessage, 'Please call help!');
      expect(restored.contacts.length, 1);
      expect(restored.contacts.first.name, 'Mom');
      expect(restored.contacts.first.phone, '+15551234567');
    });

    test('falls back to safe defaults for empty JSON', () {
      final restored = AppSettings.fromJson({});
      expect(restored.enabledSounds.length, 4);
      expect(restored.gestureMode, SosGestureMode.longPress);
      expect(restored.vibrationEnabled, isTrue);
    });
  });
}
