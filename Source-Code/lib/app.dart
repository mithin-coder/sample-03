import 'package:material_ui/material_ui.dart';

import 'providers/alert_controller.dart';
import 'screens/alert_overlay.dart';
import 'screens/history_screen.dart';
import 'screens/monitor_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/sos_countdown_overlay.dart';
import 'theme/app_theme.dart';

class SafeDeafApp extends StatefulWidget {
  const SafeDeafApp({super.key, this.controller});

  final AlertController? controller;

  @override
  State<SafeDeafApp> createState() => _SafeDeafAppState();
}

class _SafeDeafAppState extends State<SafeDeafApp> {
  late final AlertController _controller;
  late final bool _ownsController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? AlertController();
    _controller.initialize();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SafeDeaf Alert',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final destinations = <Widget>[
            MonitorScreen(
              controller: _controller,
              onOpenSettings: () => setState(() => _selectedIndex = 2),
            ),
            HistoryScreen(controller: _controller),
            SettingsScreen(controller: _controller),
          ];

          return Stack(
            children: [
              Scaffold(
                body: IndexedStack(index: _selectedIndex, children: destinations),
                bottomNavigationBar: NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) => setState(() => _selectedIndex = index),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.hearing_disabled_outlined),
                      selectedIcon: Icon(Icons.hearing_disabled_rounded),
                      label: 'Monitor',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.history_outlined),
                      selectedIcon: Icon(Icons.history_rounded),
                      label: 'History',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.tune_outlined),
                      selectedIcon: Icon(Icons.tune_rounded),
                      label: 'Settings',
                    ),
                  ],
                ),
              ),
              if (_controller.isSosCountingDown)
                SosCountdownOverlay(
                  secondsLeft: _controller.sosCountdown,
                  contactCount: _controller.settings.contacts.length,
                  onCancel: _controller.cancelSosCountdown,
                  onSendNow: () => _controller.sendSosImmediately(source: 'gesture'),
                ),
              if (_controller.activeAlert != null)
                AlertOverlay(
                  type: _controller.activeAlert!,
                  source: _controller.activeAlertSource,
                  flashOn: _controller.flashOn,
                  screenFlashEnabled: _controller.settings.screenFlashEnabled,
                  onDismiss: _controller.dismissAlert,
                ),
            ],
          );
        },
      ),
    );
  }
}
