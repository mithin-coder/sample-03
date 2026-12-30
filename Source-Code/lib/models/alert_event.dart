import 'alert_sound.dart';

class AlertEvent {
  const AlertEvent({
    required this.id,
    required this.type,
    required this.timestamp,
    required this.source,
    this.note,
  });

  final String id;
  final AlertSoundType type;
  final DateTime timestamp;

  /// e.g. "mic", "test", "gesture"
  final String source;
  final String? note;

  String get sourceLabel => switch (source) {
        'mic' => 'Live Mic',
        'test' => 'Test Alert',
        'gesture' => 'One-Gesture SOS',
        _ => 'Alert',
      };

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.id,
        'timestamp': timestamp.toIso8601String(),
        'source': source,
        'note': note,
      };

  factory AlertEvent.fromJson(Map<String, dynamic> json) {
    return AlertEvent(
      id: json['id']?.toString() ?? DateTime.now().microsecondsSinceEpoch.toString(),
      type: AlertSoundType.fromId(json['type']?.toString()) ?? AlertSoundType.alarm,
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ?? DateTime.now(),
      source: json['source']?.toString() ?? 'mic',
      note: json['note']?.toString(),
    );
  }
}
