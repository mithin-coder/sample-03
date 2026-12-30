import 'package:flutter_test/flutter_test.dart';
import 'package:safedeaf_alert/models/alert_sound.dart';

void main() {
  group('AlertSoundType', () {
    test('monitorable contains only the 4 emergency sounds', () {
      expect(AlertSoundType.monitorable.length, 4);
      expect(AlertSoundType.monitorable, contains(AlertSoundType.alarm));
      expect(AlertSoundType.monitorable, contains(AlertSoundType.siren));
      expect(AlertSoundType.monitorable, contains(AlertSoundType.doorbell));
      expect(AlertSoundType.monitorable, contains(AlertSoundType.babyCry));
      expect(AlertSoundType.monitorable, isNot(contains(AlertSoundType.sos)));
    });

    test('fromId returns matching enum value or null', () {
      expect(AlertSoundType.fromId('alarm'), AlertSoundType.alarm);
      expect(AlertSoundType.fromId('siren'), AlertSoundType.siren);
      expect(AlertSoundType.fromId('doorbell'), AlertSoundType.doorbell);
      expect(AlertSoundType.fromId('babyCry'), AlertSoundType.babyCry);
      expect(AlertSoundType.fromId('sos'), AlertSoundType.sos);
      expect(AlertSoundType.fromId('unknown'), isNull);
      expect(AlertSoundType.fromId(null), isNull);
    });

    test('every sound has a non-empty vibration pattern and positive flash interval', () {
      for (final type in AlertSoundType.values) {
        expect(type.vibrationPattern, isNotEmpty);
        expect(type.flashIntervalMs, greaterThan(0));
        expect(type.label, isNotEmpty);
      }
    });
  });
}
