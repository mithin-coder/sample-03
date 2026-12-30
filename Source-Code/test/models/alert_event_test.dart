import 'package:flutter_test/flutter_test.dart';
import 'package:safedeaf_alert/models/alert_event.dart';
import 'package:safedeaf_alert/models/alert_sound.dart';

void main() {
  group('AlertEvent', () {
    test('round-trips through JSON serialization', () {
      final now = DateTime(2026, 12, 30, 17, 30);
      final original = AlertEvent(
        id: 'evt-1',
        type: AlertSoundType.doorbell,
        timestamp: now,
        source: 'mic',
        note: 'Front door chime',
      );

      final restored = AlertEvent.fromJson(original.toJson());
      expect(restored.id, original.id);
      expect(restored.type, AlertSoundType.doorbell);
      expect(restored.timestamp, now);
      expect(restored.source, 'mic');
      expect(restored.note, 'Front door chime');
      expect(restored.sourceLabel, 'Live Mic');
    });

    test('maps source labels accurately', () {
      final now = DateTime(2026, 12, 30);
      expect(
        AlertEvent(id: '1', type: AlertSoundType.alarm, timestamp: now, source: 'test').sourceLabel,
        'Test Alert',
      );
      expect(
        AlertEvent(id: '2', type: AlertSoundType.sos, timestamp: now, source: 'gesture').sourceLabel,
        'One-Gesture SOS',
      );
    });
  });
}
