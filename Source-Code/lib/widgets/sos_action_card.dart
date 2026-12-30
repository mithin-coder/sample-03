import 'package:material_ui/material_ui.dart';

import '../models/sos_settings.dart';
import '../theme/app_theme.dart';

class SosActionCard extends StatelessWidget {
  const SosActionCard({
    super.key,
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
