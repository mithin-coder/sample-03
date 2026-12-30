import 'package:material_ui/material_ui.dart';

import '../models/alert_sound.dart';

class SoundProfileCard extends StatelessWidget {
  const SoundProfileCard({
    super.key,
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
                Semantics(
                  label: 'Enable ${sound.label} alerts',
                  child: Switch.adaptive(
                    value: enabled,
                    onChanged: (_) => onToggle(),
                    activeThumbColor: sound.color,
                  ),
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
                label: const Text(
                  'Test Alert',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
