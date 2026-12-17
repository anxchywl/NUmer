import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/shell/notification_prompt.dart';
import 'package:numer_app/core/notifications/notification_permission.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/notifications/permission_fakes.dart';

void main() {
  late PermissionMessaging messaging;
  late NotificationPermission permission;

  Future<void> pumpAsk(WidgetTester tester, AuthorizationStatus status) async {
    SharedPreferences.setMockInitialValues({});
    messaging = PermissionMessaging(status);
    permission = NotificationPermission(
      messaging: messaging,
      platform: TargetPlatform.iOS,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: NumerTheme.build(
          seed: Colors.indigo,
          brightness: Brightness.light,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => maybeAskForNotifications(context, permission),
            child: const Text('Open shell'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open shell'));
    await tester.pumpAndSettle();
  }

  testWidgets('the reason comes first and turning on asks the system', (
    tester,
  ) async {
    await pumpAsk(tester, AuthorizationStatus.notDetermined);

    expect(find.text('Turn on notifications?'), findsOneWidget);
    expect(messaging.requests, 0);

    await tester.tap(find.text('Turn on'));
    await tester.pumpAndSettle();

    expect(messaging.requests, 1);
  });

  testWidgets('cancel shows neither prompt again in the same launch', (
    tester,
  ) async {
    await pumpAsk(tester, AuthorizationStatus.notDetermined);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open shell'));
    await tester.pumpAndSettle();

    expect(messaging.requests, 0);
    expect(find.text('Turn on notifications?'), findsNothing);
  });

  test('a switch turned on asks the system, one staying on does not', () async {
    SharedPreferences.setMockInitialValues({});
    final messaging = PermissionMessaging(AuthorizationStatus.notDetermined);
    final permission = NotificationPermission(
      messaging: messaging,
      platform: TargetPlatform.iOS,
    );
    var switches = [true, false, true];
    final watch = NotificationSwitchWatch(() => switches, permission);

    watch.check();
    switches = [false, false, true];
    watch.check();
    await pumpEventQueue();
    expect(messaging.requests, 0);

    switches = [false, true, true];
    watch.check();
    await pumpEventQueue();
    expect(messaging.requests, 1);
  });

  testWidgets('an account that already allowed them is not asked', (
    tester,
  ) async {
    await pumpAsk(tester, AuthorizationStatus.authorized);

    expect(find.text('Turn on notifications?'), findsNothing);
    expect(messaging.requests, 0);
  });
}
