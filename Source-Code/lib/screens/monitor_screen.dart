import 'package:material_ui/material_ui.dart';

import '../models/alert_sound.dart';
import '../providers/alert_controller.dart';
import '../utils/formatters.dart';
import '../widgets/sos_action_card.dart';
import '../widgets/sound_profile_card.dart';
import '../widgets/status_badge.dart';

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
              StatusBadge(isListening: isListening),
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
                      tooltip: 'Dismiss message',
                      onPressed: controller.clearSosBanner,
                      icon: Icon(Icons.close, color: colors.onErrorContainer, size: 18),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 18),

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
                          ? 'Level: ${formatPercent(controller.soundLevel)}'
                          : 'Sensitivity: ${formatPercent(settings.sensitivity)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isListening ? Colors.white.withValues(alpha: 0.9) : colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      isListening && controller.dominantFreqHz > 0
                          ? formatFrequencyHz(controller.dominantFreqHz)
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
                  child: Semantics(
                    button: true,
                    label: isListening ? 'Stop listening for emergency sounds' : 'Start listening for emergency sounds',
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
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          SosActionCard(
            settings: settings,
            onTriggerSos: () => controller.startSosCountdown(source: 'gesture'),
            onConfigure: onOpenSettings,
          ),

          const SizedBox(height: 22),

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

          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.94,
            children: AlertSoundType.monitorable.map((sound) {
              final enabled = settings.enabledSounds.contains(sound);
              return SoundProfileCard(
                sound: sound,
                enabled: enabled,
                onToggle: () => controller.toggleSoundType(sound),
                onTest: () => controller.triggerAlert(sound, source: 'test'),
              );
            }).toList(),
          ),

          const SizedBox(height: 18),

          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lightbulb_outline_rounded, color: colors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Quick Safety Tip',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Keep your phone face-up on a bedside table at night so screen flashes and strong vibrations wake you immediately.',
                          style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
