import 'package:material_ui/material_ui.dart';

import '../models/alert_sound.dart';
import '../models/sos_settings.dart';
import '../providers/alert_controller.dart';
import '../theme/app_theme.dart';

class MonitorScreen extends StatelessWidget {
  const MonitorScreen({
    super.key,
    required this.controller,
    required this.onOpenSettings,
  });

  final AlertController controller;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final settings = controller.settings;
    final isListening = controller.isMonitoring;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.hearing_disabled_rounded, color: colors.onPrimaryContainer),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SafeDeaf Alert',
                      style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    Text(
                      'Vibration, flash & SOS safety',
                      style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              _StatusBadge(isListening: isListening),
            ],
          ),

          if (controller.lastSosBanner != null) ...[
            const SizedBox(height: 14),
            Material(
              color: colors.errorContainer,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: colors.onErrorContainer),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        controller.lastSosBanner!,
                        style: TextStyle(
                          color: colors.onErrorContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: controller.clearSosBanner,
                      icon: Icon(Icons.close, color: colors.onErrorContainer, size: 18),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 18),

          // Main Monitoring Hero Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isListening
                    ? [const Color(0xFF00796B), const Color(0xFF00BFA5)]
                    : [colors.surfaceContainerHighest, colors.surfaceContainer],
              ),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: isListening
                    ? Colors.tealAccent.withValues(alpha: 0.45)
                    : colors.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isListening ? 'LIVE SOUND MONITOR ACTIVE' : 'SOUND MONITOR PAUSED',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                              color: isListening ? Colors.white70 : colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isListening
                                ? 'Watching for emergency sounds'
                                : 'Tap Start to listen nearby',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: isListening ? Colors.white : colors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      isListening ? Icons.graphic_eq_rounded : Icons.mic_off_rounded,
                      size: 38,
                      color: isListening ? Colors.white : colors.onSurfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Live audio meter
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    minHeight: 12,
                    value: isListening ? controller.soundLevel : 0,
                    backgroundColor: isListening
                        ? Colors.black.withValues(alpha: 0.25)
                        : colors.onSurface.withValues(alpha: 0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isListening
                          ? (controller.soundLevel > 0.65 ? Colors.amberAccent : Colors.white)
                          : colors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isListening
                          ? 'Level: ${(controller.soundLevel * 100).round()}%'
                          : 'Sensitivity: ${(settings.sensitivity * 100).round()}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isListening ? Colors.white.withValues(alpha: 0.9) : colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      isListening && controller.dominantFreqHz > 0
                          ? '${controller.dominantFreqHz.round()} Hz'
                          : '${settings.enabledSounds.length} of 4 active',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isListening ? Colors.white.withValues(alpha: 0.9) : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                if (controller.statusMessage != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    controller.statusMessage!,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isListening ? Colors.white : colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: controller.toggleMonitoring,
                    style: FilledButton.styleFrom(
                      backgroundColor: isListening ? Colors.white : colors.primary,
                      foregroundColor: isListening ? const Color(0xFF00695C) : colors.onPrimary,
                    ),
                    icon: Icon(isListening ? Icons.stop_circle_outlined : Icons.mic_rounded),
                    label: Text(isListening ? 'Stop Listening' : 'Start Listening'),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // One-Gesture SOS Card
          _SosActionCard(
            settings: settings,
            onTriggerSos: () => controller.startSosCountdown(source: 'gesture'),
            onConfigure: onOpenSettings,
          ),

          const SizedBox(height: 22),

          // Sound profiles header
          Row(
            children: [
              Expanded(
                child: Text(
                  'Emergency Sounds & Test Alerts',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                'Tap Test to preview',
                style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 2x2 grid of the 4 core sound profiles
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.94,
            children: AlertSoundType.monitorable.map((sound) {
              final enabled = settings.enabledSounds.contains(sound);
              return _SoundProfileCard(
                sound: sound,
                enabled: enabled,
                onToggle: () => controller.toggleSoundType(sound),
                onTest: () => controller.triggerAlert(sound, source: 'test'),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.isListening});

  final bool isListening;

  @override
  Widget build(BuildContext context) {
    final bg = isListening ? Colors.teal.withValues(alpha: 0.16) : Colors.grey.withValues(alpha: 0.18);
    final fg = isListening ? Colors.teal : Colors.grey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fg.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(shape: BoxShape.circle, color: fg),
          ),
          const SizedBox(width: 6),
          Text(
            isListening ? 'LIVE' : 'IDLE',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: fg,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

class _SosActionCard extends StatelessWidget {
  const _SosActionCard({
    required this.settings,
    required this.onTriggerSos,
    required this.onConfigure,
  });

  final AppSettings settings;
  final VoidCallback onTriggerSos;
  final VoidCallback onConfigure;

  @override
  Widget build(BuildContext context) {
    final mode = settings.gestureMode;
    return GestureDetector(
      onDoubleTap: mode == SosGestureMode.doubleTap ? onTriggerSos : null,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppTheme.sosRed.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.sosRed.withValues(alpha: 0.55), width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.sos_rounded, color: AppTheme.sosRed, size: 28),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'One-Gesture Emergency SOS',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          color: AppTheme.sosRed,
                        ),
                      ),
                      Text(
                        '${mode.label}${settings.shakeSosEnabled ? ' • Shake enabled' : ''}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Configure SOS',
                  onPressed: onConfigure,
                  icon: const Icon(Icons.tune_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onLongPress: onTriggerSos,
                    child: FilledButton.icon(
                      onPressed: mode == SosGestureMode.doubleTap ? null : onTriggerSos,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.sosRed,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: AppTheme.sosRed.withValues(alpha: 0.8),
                        disabledForegroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.emergency_rounded),
                      label: Text(
                        mode == SosGestureMode.doubleTap
                            ? 'Double-Tap Card for SOS'
                            : 'Tap or Hold for SOS',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              settings.contacts.isEmpty
                  ? 'No emergency contact added yet — tap the tune icon to set one up.'
                  : 'Ready to alert ${settings.contacts.length} contact(s)${settings.includeLocation ? ' with GPS location.' : '.'}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _SoundProfileCard extends StatelessWidget {
  const _SoundProfileCard({
    required this.sound,
    required this.enabled,
    required this.onToggle,
    required this.onTest,
  });

  final AlertSoundType sound;
  final bool enabled;
  final VoidCallback onToggle;
  final VoidCallback onTest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: sound.color.withValues(alpha: enabled ? 0.16 : 0.07),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    sound.icon,
                    color: enabled ? sound.color : colors.onSurfaceVariant,
                    size: 22,
                  ),
                ),
                const Spacer(),
                Switch.adaptive(
                  value: enabled,
                  onChanged: (_) => onToggle(),
                  activeThumbColor: sound.color,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              sound.label,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(
              sound.patternLabel,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 36,
              child: OutlinedButton.icon(
                onPressed: onTest,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  side: BorderSide(color: sound.color.withValues(alpha: 0.6)),
                  foregroundColor: sound.color,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.flash_on_rounded, size: 16),
                label: const Text('Test Alert', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
