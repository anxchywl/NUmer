import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/links/invite_inbox.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/groups/groups_harness.dart' show FakeInvites;
import 'app_shell_notification_test.dart' show ReflectionState;
import 'shell_fakes.dart';

Future<FakeInvites> _pump(WidgetTester tester, {AppState? state}) async {
  SharedPreferences.setMockInitialValues({});
  final invites = FakeInvites();
  await pumpShell(
    tester,
    AppConfigService(
      prefs: await SharedPreferences.getInstance(),
      fetch: () async => null,
      build: 10,
    ),
    invites: invites,
    state: state,
  );
  await _settle(tester);
  return invites;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

int _tab(WidgetTester tester) =>
    tester.widget<NumerTabBar>(find.byType(NumerTabBar)).currentIndex;

void main() {
  tearDown(InviteInbox.instance.clear);

  testWidgets('an invite that started the app opens over home', (tester) async {
    InviteInbox.instance.add('k7Qm2XpA');
    await _pump(tester);
    expect(find.byType(JoinInviteSheet), findsOneWidget);
    expect(_tab(tester), 0);
  });

  testWidgets('joining ends on the groups tab', (tester) async {
    await _pump(tester);
    InviteInbox.instance.add('k7Qm2XpA');
    await _settle(tester);
    await tester.tap(find.text('Join group'));
    await _settle(tester);
    expect(find.byType(JoinInviteSheet), findsNothing);
    expect(_tab(tester), 3);
    expect(find.text('You joined the group'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('closing an invite leaves you where you were', (tester) async {
    final invites = await _pump(tester);
    InviteInbox.instance.add('k7Qm2XpA');
    await _settle(tester);
    await tester.tapAt(const Offset(200, 40));
    await _settle(tester);
    expect(find.byType(JoinInviteSheet), findsNothing);
    expect(_tab(tester), 0);
    expect(invites.calls, ['preview k7Qm2XpA']);
  });

  testWidgets('a session note waits until the invite is closed', (
    tester,
  ) async {
    final state = ReflectionState();
    await _pump(tester, state: state);
    InviteInbox.instance.add('k7Qm2XpA');
    await _settle(tester);
    state.finishSession();
    await _settle(tester);
    expect(find.byType(ReflectionBottomSheet), findsNothing);

    await tester.tapAt(const Offset(200, 40));
    await _settle(tester);
    expect(find.byType(JoinInviteSheet), findsNothing);
    expect(find.byType(ReflectionBottomSheet), findsOneWidget);
  });
}
