import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/alert_event.dart';
import '../models/alert_sound.dart';
import '../models/sos_settings.dart';
import '../services/hardware_service.dart';
import '../services/storage_service.dart';

class AlertController extends ChangeNotifier {
  AlertController({
    HardwareService? hardware,
    StorageService? storage,
  })  : _hardware = hardware ?? HardwareService(),
        _storage = storage ?? StorageService();

  final HardwareService _hardware;
  final StorageService _storage;

  AppSettings _settings = const AppSettings();
  List<AlertEvent> _history = [];

  bool _initialized = false;
  bool _isMonitoring = false;
  bool _micPermissionDenied = false;
  double _soundLevel = 0.0;
  double _dominantFreqHz = 0.0;
  String? _statusMessage;

  AlertSoundType? _activeAlert;
  String _activeAlertSource = 'test';
  bool _flashOn = false;
  Timer? _flashTimer;

  int _sosCountdown = 0;
  Timer? _sosTimer;
  String? _lastSosBanner;

  StreamSubscription<AudioDetectionEvent>? _audioSub;
  StreamSubscription<String>? _gestureSub;

  AppSettings get settings => _settings;
  List<AlertEvent> get history => List.unmodifiable(_history);
  int get soundAlertCount =>
      _history.where((e) => e.type != AlertSoundType.sos).length;
  int get sosAlertCount =>
      _history.where((e) => e.type == AlertSoundType.sos).length;
  bool get initialized => _initialized;
  bool get isMonitoring => _isMonitoring;
  bool get micPermissionDenied => _micPermissionDenied;
  double get soundLevel => _soundLevel;
  double get dominantFreqHz => _dominantFreqHz;
  String? get statusMessage => _statusMessage;

  AlertSoundType? get activeAlert => _activeAlert;
  String get activeAlertSource => _activeAlertSource;
  bool get flashOn => _flashOn;
  bool get isSosCountingDown => _sosCountdown > 0;
  int get sosCountdown => _sosCountdown;
  String? get lastSosBanner => _lastSosBanner;

  Future<void> initialize() async {
    if (_initialized) return;
    _settings = await _storage.loadSettings();
    _history = await _storage.loadHistory();
    _initialized = true;

    _gestureSub = _hardware.gestureEvents.listen((event) {
      if (event == 'shake' && _settings.shakeSosEnabled) {
        startSosCountdown(source: 'gesture');
      }
    });
    await _hardware.setShakeDetection(_settings.shakeSosEnabled);
    notifyListeners();
  }

  Future<void> toggleMonitoring() async {
    if (_isMonitoring) {
      await stopMonitoring();
    } else {
      await startMonitoring();
    }
  }

  Future<void> startMonitoring() async {
    _statusMessage = null;
    _micPermissionDenied = false;

    final hasPerm = await _hardware.hasMicPermission();
    final granted = hasPerm || await _hardware.requestMicPermission();
    if (!granted) {
      _micPermissionDenied = true;
      _statusMessage = 'Microphone permission needed for live sound detection. You can still test all alerts below.';
      notifyListeners();
      return;
    }

    final started = await _hardware.startListening(sensitivity: _settings.sensitivity);
    if (!started) {
      _statusMessage = 'Live microphone could not start on this device. Use Test Alerts to preview vibrations & flashes.';
      notifyListeners();
      return;
    }

    _audioSub?.cancel();
    _audioSub = _hardware.audioEvents.listen(_handleAudioEvent);
    _isMonitoring = true;
    _statusMessage = 'Listening for emergency sounds...';
    notifyListeners();
  }

  Future<void> stopMonitoring() async {
    await _audioSub?.cancel();
    _audioSub = null;
    await _hardware.stopListening();
    _isMonitoring = false;
    _soundLevel = 0.0;
    _dominantFreqHz = 0.0;
    _statusMessage = 'Monitoring paused.';
    notifyListeners();
  }

  void _handleAudioEvent(AudioDetectionEvent event) {
    _soundLevel = event.level;
    _dominantFreqHz = event.freqHz;

    final detected = AlertSoundType.fromId(event.detectedId);
    if (detected != null &&
        detected.isMonitorable &&
        _settings.enabledSounds.contains(detected) &&
        _activeAlert == null) {
      triggerAlert(detected, source: 'mic');
    } else {
      notifyListeners();
    }
  }

  Future<void> triggerAlert(
    AlertSoundType type, {
    String source = 'test',
    String? note,
  }) async {
    _flashTimer?.cancel();
    _activeAlert = type;
    _activeAlertSource = source;
    _flashOn = true;

    final event = AlertEvent(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: type,
      timestamp: DateTime.now(),
      source: source,
      note: note,
    );
    _history = [event, ..._history];
    unawaited(_storage.saveHistory(_history));

    if (_settings.vibrationEnabled) {
      unawaited(_hardware.vibratePattern(type.vibrationPattern, repeat: 0));
    }

    if (_settings.torchFlashEnabled) {
      unawaited(_hardware.setTorch(true));
    }

    _flashTimer = Timer.periodic(
      Duration(milliseconds: type.flashIntervalMs),
      (_) {
        _flashOn = !_flashOn;
        if (_settings.torchFlashEnabled) {
          unawaited(_hardware.setTorch(_flashOn));
        }
        notifyListeners();
      },
    );

    notifyListeners();
  }

  Future<void> dismissAlert() async {
    _flashTimer?.cancel();
    _flashTimer = null;
    _activeAlert = null;
    _flashOn = false;
    notifyListeners();
    await _hardware.stopVibration();
    await _hardware.setTorch(false);
  }

  void startSosCountdown({String source = 'gesture'}) {
    if (_sosCountdown > 0) return;
    _sosCountdown = 3;
    _lastSosBanner = null;

    if (_settings.vibrationEnabled) {
      unawaited(_hardware.vibratePattern(AlertSoundType.sos.vibrationPattern, repeat: 0));
    }

    _sosTimer?.cancel();
    _sosTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_sosCountdown <= 1) {
        timer.cancel();
        _sosTimer = null;
        _sosCountdown = 0;
        unawaited(_dispatchSos(source: source));
      } else {
        _sosCountdown--;
        notifyListeners();
      }
    });
    notifyListeners();
  }

  void cancelSosCountdown() {
    _sosTimer?.cancel();
    _sosTimer = null;
    _sosCountdown = 0;
    unawaited(_hardware.stopVibration());
    _lastSosBanner = 'SOS cancelled.';
    notifyListeners();
  }

  Future<void> sendSosImmediately({String source = 'gesture'}) async {
    _sosTimer?.cancel();
    _sosTimer = null;
    _sosCountdown = 0;
    await _dispatchSos(source: source);
  }

  Future<void> _dispatchSos({required String source}) async {
    var message = _settings.sosMessage;
    String? locationNote;
    if (_settings.includeLocation) {
      final point = await _hardware.getLastLocation();
      if (point != null) {
        message = '$message\nLocation: ${point.mapsUrl}';
        locationNote = 'With GPS location';
      }
    }

    final phones = _settings.contacts
        .map((c) => c.phone.trim())
        .where((p) => p.isNotEmpty)
        .join(',');

    final sent = await _hardware.sendSosSms(phone: phones, message: message);
    _lastSosBanner = sent
        ? 'SOS message opened in SMS${phones.isNotEmpty ? ' for your contacts' : ''}.'
        : 'SOS triggered! Add an emergency contact or allow SMS on Android.';

    await triggerAlert(
      AlertSoundType.sos,
      source: source,
      note: locationNote ?? (phones.isNotEmpty ? 'Sent to ${_settings.contacts.length} contact(s)' : 'No contact saved'),
    );
  }

  void clearSosBanner() {
    _lastSosBanner = null;
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings updated) async {
    final prevShake = _settings.shakeSosEnabled;
    final prevSensitivity = _settings.sensitivity;
    _settings = updated;
    notifyListeners();
    await _storage.saveSettings(_settings);

    if (prevShake != _settings.shakeSosEnabled) {
      await _hardware.setShakeDetection(_settings.shakeSosEnabled);
    }
    if (_isMonitoring && prevSensitivity != _settings.sensitivity) {
      await _hardware.updateSensitivity(_settings.sensitivity);
    }
  }

  Future<void> toggleSoundType(AlertSoundType type) async {
    final next = Set<AlertSoundType>.from(_settings.enabledSounds);
    if (next.contains(type)) {
      if (next.length == 1) return; // Always keep at least one active sound.
      next.remove(type);
    } else {
      next.add(type);
    }
    await updateSettings(_settings.copyWith(enabledSounds: next));
  }

  Future<void> addContact(EmergencyContact contact) async {
    final list = [..._settings.contacts, contact];
    await updateSettings(_settings.copyWith(contacts: list));
  }

  Future<void> removeContactAt(int index) async {
    final list = [..._settings.contacts];
    if (index < 0 || index >= list.length) return;
    list.removeAt(index);
    await updateSettings(_settings.copyWith(contacts: list));
  }

  Future<void> clearHistory() async {
    _history = [];
    await _storage.saveHistory(_history);
    notifyListeners();
  }

  Future<void> requestLocationPermission() => _hardware.requestLocationPermission();

  @override
  void dispose() {
    _flashTimer?.cancel();
    _sosTimer?.cancel();
    _audioSub?.cancel();
    _gestureSub?.cancel();
    _hardware.stopListening();
    _hardware.stopVibration();
    _hardware.setTorch(false);
    super.dispose();
  }
}
