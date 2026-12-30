import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safedeaf_alert/app.dart';
import 'package:safedeaf_alert/models/alert_sound.dart';
import 'package:safedeaf_alert/providers/alert_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('SafeDeaf Alert renders Monitor, History, and Settings tabs', (tester) async {
    await tester.pumpWidget(const SafeDeafApp());
    await tester.pumpAndSettle();

    expect(find.text('SafeDeaf Alert'), findsOneWidget);
    expect(find.text('Monitor'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    final listScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('Alarm'), 250, scrollable: listScrollable);
    expect(find.text('Alarm'), findsOneWidget);
    expect(find.text('Siren'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Doorbell'), 250, scrollable: listScrollable);
    expect(find.text('Doorbell'), findsOneWidget);
    expect(find.text('Baby Cry'), findsOneWidget);
  });

  testWidgets('Triggering an alert opens flashing overlay and logs to history', (tester) async {
    final controller = AlertController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(SafeDeafApp(controller: controller));
    await tester.pumpAndSettle();

    await controller.triggerAlert(AlertSoundType.alarm, source: 'test');
    await tester.pump();

    expect(find.text('ALARM'), findsOneWidget);
    expect(find.text("I'M SAFE  •  DISMISS"), findsOneWidget);

    await tester.tap(find.text("I'M SAFE  •  DISMISS"));
    await tester.pumpAndSettle();

    expect(find.text("I'M SAFE  •  DISMISS"), findsNothing);
    expect(controller.history.length, 1);
    expect(controller.history.first.type, AlertSoundType.alarm);
  });

  testWidgets('One-gesture SOS countdown can be cancelled', (tester) async {
    final controller = AlertController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(SafeDeafApp(controller: controller));
    await tester.pumpAndSettle();

    controller.startSosCountdown(source: 'gesture');
    await tester.pump();

    expect(find.text('SENDING EMERGENCY SOS'), findsOneWidget);
    expect(find.text('CANCEL SOS'), findsOneWidget);

    await tester.tap(find.text('CANCEL SOS'));
    await tester.pumpAndSettle();

    expect(find.text('SENDING EMERGENCY SOS'), findsNothing);
    expect(controller.isSosCountingDown, isFalse);
  });
}
