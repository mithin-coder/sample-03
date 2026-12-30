import 'package:material_ui/material_ui.dart';

import '../models/alert_sound.dart';

/// Full-screen high-contrast flashing alert overlay designed to grab a deaf
/// user's attention immediately day or night.
class AlertOverlay extends StatelessWidget {
  const AlertOverlay({
    super.key,
    required this.type,
    required this.source,
    required this.flashOn,
    required this.screenFlashEnabled,
    required this.onDismiss,
  });

  final AlertSoundType type;
  final String source;
  final bool flashOn;
  final bool screenFlashEnabled;
  final VoidCallback onDismiss;

  String get _sourceBadge => switch (source) {
        'mic' => 'LIVE MICROPHONE',
        'gesture' => 'ONE-GESTURE SOS',
        _ => 'TEST ALERT',
      };

  @override
  Widget build(BuildContext context) {
    final isBright = screenFlashEnabled ? flashOn : true;
    final background = isBright ? type.color : Colors.black;
    final foreground = Colors.white;
    final accentFill = isBright ? Colors.black.withValues(alpha: 0.25) : type.color;

    return Positioned.fill(
      child: Semantics(
        liveRegion: true,
        label: '${type.label} alert active. ${type.subtitle}. Tap I am safe to dismiss.',
        child: Material(
        color: background,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Top source pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: accentFill,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 1.5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.vibration_rounded, color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        _sourceBadge,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),

                // Center pulsing visual alert
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      width: isBright ? 170 : 148,
                      height: isBright ? 170 : 148,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isBright ? Colors.white : type.color.withValues(alpha: 0.28),
                        border: Border.all(color: Colors.white, width: 6),
                      ),
                      child: Icon(
                        type.icon,
                        size: 86,
                        color: isBright ? type.color : Colors.white,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      type.label.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: foreground,
                        fontSize: 42,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.6,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      type.subtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: foreground.withValues(alpha: 0.92),
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'Pattern: ${type.patternLabel}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),

                // Giant dismiss action
                SizedBox(
                  width: double.infinity,
                  height: 68,
                  child: FilledButton.icon(
                    onPressed: onDismiss,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    icon: const Icon(Icons.check_circle_rounded, size: 28),
                    label: const Text(
                      "I'M SAFE  •  DISMISS",
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    );
  }
}
