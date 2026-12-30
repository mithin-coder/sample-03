import 'alert_sound.dart';

enum SosGestureMode {
  longPress,
  doubleTap,
  shake;

  String get label => switch (this) {
        SosGestureMode.longPress => 'Hold SOS Button',
        SosGestureMode.doubleTap => 'Double-Tap SOS Card',
        SosGestureMode.shake => 'Shake Phone',
      };

  String get hint => switch (this) {
        SosGestureMode.longPress => 'Press and hold the red SOS button for 1 second',
        SosGestureMode.doubleTap => 'Quickly double-tap the SOS card to trigger',
        SosGestureMode.shake => 'Shake your phone firmly to start SOS countdown',
      };

  static SosGestureMode fromId(String? id) {
    for (final mode in SosGestureMode.values) {
      if (mode.name == id) return mode;
    }
    return SosGestureMode.longPress;
  }
}

class EmergencyContact {
  const EmergencyContact({
    required this.name,
    required this.phone,
  });

  final String name;
  final String phone;

  Map<String, dynamic> toJson() => {'name': name, 'phone': phone};

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
    );
  }
}

class AppSettings {
  const AppSettings({
    this.enabledSounds = const {
      AlertSoundType.alarm,
      AlertSoundType.siren,
      AlertSoundType.doorbell,
      AlertSoundType.babyCry,
    },
    this.sensitivity = 0.65,
    this.vibrationEnabled = true,
    this.torchFlashEnabled = true,
    this.screenFlashEnabled = true,
    this.shakeSosEnabled = true,
    this.gestureMode = SosGestureMode.longPress,
    this.includeLocation = true,
    this.sosMessage = 'EMERGENCY! I am deaf and need urgent help. Please check on me immediately.',
    this.contacts = const [],
  });

  final Set<AlertSoundType> enabledSounds;
  final double sensitivity;
  final bool vibrationEnabled;
  final bool torchFlashEnabled;
  final bool screenFlashEnabled;
  final bool shakeSosEnabled;
  final SosGestureMode gestureMode;
  final bool includeLocation;
  final String sosMessage;
  final List<EmergencyContact> contacts;

  AppSettings copyWith({
    Set<AlertSoundType>? enabledSounds,
    double? sensitivity,
    bool? vibrationEnabled,
    bool? torchFlashEnabled,
    bool? screenFlashEnabled,
    bool? shakeSosEnabled,
    SosGestureMode? gestureMode,
    bool? includeLocation,
    String? sosMessage,
    List<EmergencyContact>? contacts,
  }) {
    return AppSettings(
      enabledSounds: enabledSounds ?? this.enabledSounds,
      sensitivity: sensitivity ?? this.sensitivity,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      torchFlashEnabled: torchFlashEnabled ?? this.torchFlashEnabled,
      screenFlashEnabled: screenFlashEnabled ?? this.screenFlashEnabled,
      shakeSosEnabled: shakeSosEnabled ?? this.shakeSosEnabled,
      gestureMode: gestureMode ?? this.gestureMode,
      includeLocation: includeLocation ?? this.includeLocation,
      sosMessage: sosMessage ?? this.sosMessage,
      contacts: contacts ?? this.contacts,
    );
  }

  Map<String, dynamic> toJson() => {
        'enabledSounds': enabledSounds.map((e) => e.id).toList(),
        'sensitivity': sensitivity,
        'vibrationEnabled': vibrationEnabled,
        'torchFlashEnabled': torchFlashEnabled,
        'screenFlashEnabled': screenFlashEnabled,
        'shakeSosEnabled': shakeSosEnabled,
        'gestureMode': gestureMode.name,
        'includeLocation': includeLocation,
        'sosMessage': sosMessage,
        'contacts': contacts.map((c) => c.toJson()).toList(),
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final rawSounds = json['enabledSounds'];
    final parsedSounds = <AlertSoundType>{};
    if (rawSounds is List) {
      for (final item in rawSounds) {
        final t = AlertSoundType.fromId(item?.toString());
        if (t != null && t.isMonitorable) {
          parsedSounds.add(t);
        }
      }
    }

    final rawContacts = json['contacts'];
    final parsedContacts = <EmergencyContact>[];
    if (rawContacts is List) {
      for (final item in rawContacts) {
        if (item is Map<String, dynamic>) {
          parsedContacts.add(EmergencyContact.fromJson(item));
        } else if (item is Map) {
          parsedContacts.add(EmergencyContact.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    return AppSettings(
      enabledSounds: parsedSounds.isEmpty
          ? const {
              AlertSoundType.alarm,
              AlertSoundType.siren,
              AlertSoundType.doorbell,
              AlertSoundType.babyCry,
            }
          : parsedSounds,
      sensitivity: (json['sensitivity'] as num?)?.toDouble().clamp(0.2, 0.95) ?? 0.65,
      vibrationEnabled: json['vibrationEnabled'] as bool? ?? true,
      torchFlashEnabled: json['torchFlashEnabled'] as bool? ?? true,
      screenFlashEnabled: json['screenFlashEnabled'] as bool? ?? true,
      shakeSosEnabled: json['shakeSosEnabled'] as bool? ?? true,
      gestureMode: SosGestureMode.fromId(json['gestureMode']?.toString()),
      includeLocation: json['includeLocation'] as bool? ?? true,
      sosMessage: (json['sosMessage'] as String?)?.trim().isNotEmpty == true
          ? (json['sosMessage'] as String).trim()
          : 'EMERGENCY! I am deaf and need urgent help. Please check on me immediately.',
      contacts: parsedContacts,
    );
  }
}
