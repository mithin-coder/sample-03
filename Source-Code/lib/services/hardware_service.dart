import 'dart:async';

import 'package:flutter/services.dart';

class AudioDetectionEvent {
  const AudioDetectionEvent({
    required this.level,
    required this.freqHz,
    this.detectedId,
  });

  final double level;
  final double freqHz;
  final String? detectedId;
}

class GeoPoint {
  const GeoPoint({required this.lat, required this.lng});

  final double lat;
  final double lng;

  String get mapsUrl => 'https://maps.google.com/?q=$lat,$lng';
}

/// Bridges Flutter UI to the native Android hardware features
/// (vibration waveforms, camera torch flash, mic monitoring, shake gesture,
/// and SMS intent) with safe fallbacks for tests/emulators/web.
class HardwareService {
  static const _channel = MethodChannel('com.safedeaf.alert/hardware');
  static const _audioChannel = EventChannel('com.safedeaf.alert/audio');
  static const _gestureChannel = EventChannel('com.safedeaf.alert/gesture');

  Stream<AudioDetectionEvent> get audioEvents {
    return _audioChannel.receiveBroadcastStream().map((raw) {
      if (raw is Map) {
        return AudioDetectionEvent(
          level: (raw['level'] as num?)?.toDouble().clamp(0.0, 1.0) ?? 0.0,
          freqHz: (raw['freqHz'] as num?)?.toDouble() ?? 0.0,
          detectedId: raw['detected']?.toString(),
        );
      }
      return const AudioDetectionEvent(level: 0.0, freqHz: 0.0);
    }).handleError((_) {});
  }

  Stream<String> get gestureEvents {
    return _gestureChannel
        .receiveBroadcastStream()
        .map((raw) => raw?.toString() ?? '')
        .handleError((_) {});
  }

  Future<bool> hasMicPermission() async {
    try {
      return await _channel.invokeMethod<bool>('hasMicPermission') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> requestMicPermission() async {
    try {
      return await _channel.invokeMethod<bool>('requestMicPermission') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> startListening({required double sensitivity}) async {
    try {
      return await _channel.invokeMethod<bool>('startListening', {
            'sensitivity': sensitivity,
          }) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> stopListening() async {
    try {
      await _channel.invokeMethod<bool>('stopListening');
    } on PlatformException {
      // Ignore on unsupported platforms.
    } on MissingPluginException {
      // Ignore in tests/web.
    }
  }

  Future<void> updateSensitivity(double sensitivity) async {
    try {
      await _channel.invokeMethod<bool>('updateSensitivity', {
        'sensitivity': sensitivity,
      });
    } on PlatformException {
      // Ignore.
    } on MissingPluginException {
      // Ignore.
    }
  }

  Future<void> vibratePattern(List<int> pattern, {int repeat = 0}) async {
    try {
      await _channel.invokeMethod<bool>('vibratePattern', {
        'pattern': pattern,
        'repeat': repeat,
      });
    } on PlatformException {
      HapticFeedback.heavyImpact();
    } on MissingPluginException {
      HapticFeedback.heavyImpact();
    }
  }

  Future<void> stopVibration() async {
    try {
      await _channel.invokeMethod<bool>('stopVibration');
    } on PlatformException {
      // Ignore.
    } on MissingPluginException {
      // Ignore.
    }
  }

  Future<void> setTorch(bool enabled) async {
    try {
      await _channel.invokeMethod<bool>('setTorch', {'enabled': enabled});
    } on PlatformException {
      // Ignore.
    } on MissingPluginException {
      // Ignore.
    }
  }

  Future<void> setShakeDetection(bool enabled) async {
    try {
      await _channel.invokeMethod<bool>('setShakeDetection', {
        'enabled': enabled,
      });
    } on PlatformException {
      // Ignore.
    } on MissingPluginException {
      // Ignore.
    }
  }

  Future<void> requestLocationPermission() async {
    try {
      await _channel.invokeMethod<bool>('requestLocationPermission');
    } on PlatformException {
      // Ignore.
    } on MissingPluginException {
      // Ignore.
    }
  }

  Future<GeoPoint?> getLastLocation() async {
    try {
      final raw = await _channel.invokeMethod<Map<dynamic, dynamic>>('getLastLocation');
      if (raw == null) return null;
      final lat = (raw['lat'] as num?)?.toDouble();
      final lng = (raw['lng'] as num?)?.toDouble();
      if (lat == null || lng == null) return null;
      return GeoPoint(lat: lat, lng: lng);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  Future<bool> sendSosSms({required String phone, required String message}) async {
    try {
      return await _channel.invokeMethod<bool>('sendSosSms', {
            'phone': phone,
            'message': message,
          }) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
