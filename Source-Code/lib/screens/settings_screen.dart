import 'package:material_ui/material_ui.dart';

import '../models/sos_settings.dart';
import '../providers/alert_controller.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.controller});

  final AlertController controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _messageController;

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController(text: widget.controller.settings.sosMessage);
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _showAddContactDialog() async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Emergency Contact'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'e.g. Mom, Partner, Neighbor',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone number',
                hintText: '+1 555 123 4567',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (phoneCtrl.text.trim().isEmpty) return;
              Navigator.of(context).pop(true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved == true && phoneCtrl.text.trim().isNotEmpty) {
      await widget.controller.addContact(
        EmergencyContact(
          name: nameCtrl.text.trim().isEmpty ? 'Emergency Contact' : nameCtrl.text.trim(),
          phone: phoneCtrl.text.trim(),
        ),
      );
    }

    nameCtrl.dispose();
    phoneCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final settings = widget.controller.settings;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
        children: [
          Text(
            'Settings & SOS Setup',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(
            'Tune sensitivity, flashes, vibrations, and emergency contacts.',
            style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 20),

          // Alert Outputs
          const _SectionTitle('Alert Feedback'),
          Card(
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  secondary: const Icon(Icons.vibration_rounded),
                  title: const Text('Strong Vibration', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text('Distinct haptic pattern per sound type'),
                  value: settings.vibrationEnabled,
                  onChanged: (v) => widget.controller.updateSettings(
                    settings.copyWith(vibrationEnabled: v),
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile.adaptive(
                  secondary: const Icon(Icons.flash_on_rounded),
                  title: const Text('Screen Flash Alert', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text('Full-screen high-contrast strobe'),
                  value: settings.screenFlashEnabled,
                  onChanged: (v) => widget.controller.updateSettings(
                    settings.copyWith(screenFlashEnabled: v),
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile.adaptive(
                  secondary: const Icon(Icons.flashlight_on_rounded),
                  title: const Text('Camera Flashlight Strobe', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text('Flashes the back LED torch on Android'),
                  value: settings.torchFlashEnabled,
                  onChanged: (v) => widget.controller.updateSettings(
                    settings.copyWith(torchFlashEnabled: v),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Detection Sensitivity
          const _SectionTitle('Sound Detection Sensitivity'),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Mic Sensitivity', style: TextStyle(fontWeight: FontWeight.w700)),
                      Text(
                        '${(settings.sensitivity * 100).round()}%',
                        style: TextStyle(fontWeight: FontWeight.w800, color: colors.primary),
                      ),
                    ],
                  ),
                  Slider(
                    value: settings.sensitivity,
                    min: 0.2,
                    max: 0.95,
                    divisions: 15,
                    onChanged: (v) => widget.controller.updateSettings(
                      settings.copyWith(sensitivity: v),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Louder sounds only', style: theme.textTheme.bodySmall),
                      Text('Quiet sounds too', style: theme.textTheme.bodySmall),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // One-Gesture SOS Setup
          const _SectionTitle('One-Gesture SOS'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Primary SOS Gesture', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: SosGestureMode.values.map((mode) {
                      return ChoiceChip(
                        label: Text(mode.label),
                        selected: settings.gestureMode == mode,
                        selectedColor: AppTheme.sosRed.withValues(alpha: 0.2),
                        onSelected: (_) => widget.controller.updateSettings(
                          settings.copyWith(
                            gestureMode: mode,
                            shakeSosEnabled: mode == SosGestureMode.shake
                                ? true
                                : settings.shakeSosEnabled,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    settings.gestureMode.hint,
                    style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const Divider(height: 22),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.screen_rotation_rounded),
                    title: const Text('Shake Phone for SOS', style: TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: const Text('Firm shake starts the 3s countdown'),
                    value: settings.shakeSosEnabled,
                    onChanged: (v) => widget.controller.updateSettings(
                      settings.copyWith(shakeSosEnabled: v),
                    ),
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.location_on_outlined),
                    title: const Text('Include GPS Location', style: TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: const Text('Appends a Google Maps link to SOS SMS'),
                    value: settings.includeLocation,
                    onChanged: (v) async {
                      if (v) await widget.controller.requestLocationPermission();
                      await widget.controller.updateSettings(
                        settings.copyWith(includeLocation: v),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _messageController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'SOS Message Text',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (text) => widget.controller.updateSettings(
                      settings.copyWith(sosMessage: text),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Emergency Contacts
          Row(
            children: [
              const Expanded(child: _SectionTitle('Emergency Contacts')),
              TextButton.icon(
                onPressed: _showAddContactDialog,
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                label: const Text('Add'),
              ),
            ],
          ),
          Card(
            child: settings.contacts.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(Icons.contact_phone_outlined, size: 40, color: colors.onSurfaceVariant),
                        const SizedBox(height: 8),
                        const Text(
                          'No emergency contacts yet',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Add at least one trusted contact to receive your one-gesture SOS message.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.tonalIcon(
                          onPressed: _showAddContactDialog,
                          icon: const Icon(Icons.add),
                          label: const Text('Add Contact'),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < settings.contacts.length; i++) ...[
                        if (i > 0) const Divider(height: 1),
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.sosRed.withValues(alpha: 0.14),
                            child: const Icon(Icons.person_rounded, color: AppTheme.sosRed),
                          ),
                          title: Text(
                            settings.contacts[i].name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(settings.contacts[i].phone),
                          trailing: IconButton(
                            tooltip: 'Remove contact',
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () => widget.controller.removeContactAt(i),
                          ),
                        ),
                      ],
                    ],
                  ),
          ),

          const SizedBox(height: 20),

          // Wearable note
          Card(
            child: ListTile(
              leading: Icon(Icons.watch_rounded, color: colors.primary),
              title: const Text('Wearable Vibration Tip', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text(
                'Pair a smartwatch (Wear OS / Bluetooth band) and mirror phone notifications to feel SafeDeaf alerts on your wrist.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }
}
