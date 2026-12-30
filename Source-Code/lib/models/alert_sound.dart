import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum AlertSoundType {
  alarm,
  siren,
  doorbell,
  babyCry,
  sos;

  String get id => name;

  String get label => switch (this) {
        AlertSoundType.alarm => 'Alarm',
        AlertSoundType.siren => 'Siren',
        AlertSoundType.doorbell => 'Doorbell',
        AlertSoundType.babyCry => 'Baby Cry',
        AlertSoundType.sos => 'Emergency SOS',
      };

  String get subtitle => switch (this) {
        AlertSoundType.alarm => 'Fire, smoke, or security alarm',
        AlertSoundType.siren => 'Emergency vehicle or warning siren',
        AlertSoundType.doorbell => 'Visitor at the door',
        AlertSoundType.babyCry => 'Infant crying nearby',
        AlertSoundType.sos => 'One-gesture emergency alert sent',
      };

  String get patternLabel => switch (this) {
        AlertSoundType.alarm => 'Rapid strong bursts',
        AlertSoundType.siren => 'Long alternating waves',
        AlertSoundType.doorbell => 'Double chime buzz',
        AlertSoundType.babyCry => 'Steady gentle-firm pulses',
        AlertSoundType.sos => 'Morse S-O-S vibration',
      };

  IconData get icon => switch (this) {
        AlertSoundType.alarm => Icons.warning_amber_rounded,
        AlertSoundType.siren => Icons.emergency_share_rounded,
        AlertSoundType.doorbell => Icons.doorbell_rounded,
        AlertSoundType.babyCry => Icons.child_care_rounded,
        AlertSoundType.sos => Icons.sos_rounded,
      };

  Color get color => switch (this) {
        AlertSoundType.alarm => AppTheme.alarmRed,
        AlertSoundType.siren => AppTheme.sirenOrange,
        AlertSoundType.doorbell => AppTheme.doorbellBlue,
        AlertSoundType.babyCry => AppTheme.babyCryPurple,
        AlertSoundType.sos => AppTheme.sosRed,
      };

  /// Android vibration waveform timings: [wait, on, off, on, ...] in ms.
  List<int> get vibrationPattern => switch (this) {
        AlertSoundType.alarm => const [0, 350, 120, 350, 120, 600, 250],
        AlertSoundType.siren => const [0, 700, 200, 700, 200],
        AlertSoundType.doorbell => const [0, 220, 180, 220, 800],
        AlertSoundType.babyCry => const [0, 300, 250, 300, 250, 300, 650],
        // ... --- ...
        AlertSoundType.sos => const [
            0, 150, 100, 150, 100, 150, 250,
            450, 150, 450, 150, 450, 250,
            150, 100, 150, 100, 150, 500,
          ],
      };

  /// Screen/torch flash interval in milliseconds.
  int get flashIntervalMs => switch (this) {
        AlertSoundType.alarm => 180,
        AlertSoundType.siren => 260,
        AlertSoundType.doorbell => 420,
        AlertSoundType.babyCry => 500,
        AlertSoundType.sos => 200,
      };

  bool get isMonitorable => this != AlertSoundType.sos;

  static const List<AlertSoundType> monitorable = [
    AlertSoundType.alarm,
    AlertSoundType.siren,
    AlertSoundType.doorbell,
    AlertSoundType.babyCry,
  ];

  static AlertSoundType? fromId(String? id) {
    if (id == null) return null;
    for (final value in AlertSoundType.values) {
      if (value.name == id) return value;
    }
    return null;
  }
}
