import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/app/modules/open_module.dart';
import 'package:numer_app/app/numer_app.dart';
import 'package:numer_app/app/routes.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/observability/crash_reporter.dart';
import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/gradus/gradus_module.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/gradus/gradus_fakes.dart';

class _State extends FakeGradusState {
  @override
  ThemeMode get effectiveThemeMode => ThemeMode.light;

  @override
  Locale? get locale => const Locale('en');

  @override
  Color get accentColor => Colors.indigo;

  @override
  Future<void> loadThemeMode() async {}
}

class _User implements User {
  _User(this.uid);

  @override
  final String uid;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// stays uninitialized so the gate under the module shows only its loader
class _Auth extends ChangeNotifier implements AuthController {
  String? uid = 'u1';

  void become(String? next) {
    uid = next;
    notifyListeners();
  }

  @override
  User? get currentUser => uid == null ? null : _User(uid!);

  @override
  bool get isInitialized => false;

  @override
  bool get isSyncReady => false;

  @override
  bool get isBootstrapping => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<UpcomingStore> _openGradus(
  WidgetTester tester,
  _Auth auth, {
  List<int>? cancelled,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final upcoming = UpcomingStore(
    prefs,
    cancelNotification: (id) async => cancelled?.add(id),
  );
  for (final uid in ['u1', 'u2']) {
    await upcoming.put(uid, _item('clavis:$uid'));
  }
  final config = AppConfigService(
    prefs: prefs,
    fetch: () async => null,
    build: 1,
  );
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<CrashReporter>.value(value: NoopCrashReporter()),
        ChangeNotifierProvider<AppConfigService>.value(value: config),
        ChangeNotifierProvider<UpcomingStore>.value(value: upcoming),
        ChangeNotifierProvider<AppState>(create: (_) => _State()),
        ChangeNotifierProvider<AuthController>.value(value: auth),
        Provider<ModuleSession>(
          create: (_) => ModuleSession(
            idToken: ({bool forceRefresh = false}) async => 'token',
            currentUid: () => auth.uid,
            signOut: () async {},
          ),
        ),
      ],
      child: const AppRoot(),
    ),
  );
  await tester.pump();
  openModule(rootNavigatorKey.currentContext!, gradusModule);
  await _settle(tester);
  expect(find.byType(GradusModuleBody), findsOneWidget);
  return upcoming;
}

UpcomingItem _item(String id) => UpcomingItem(
  id: id,
  moduleId: 'clavis',
  kind: UpcomingKind.pianoBooking,
  title: 'Piano room',
  startsAt: DateTime.utc(2100),
  route: '/module/clavis',
);

// the loader underneath never settles
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  useGradusStorage();

  testWidgets('signing out closes an open module', (tester) async {
    final auth = _Auth();
    await _openGradus(tester, auth);

    auth.become(null);
    await _settle(tester);

    expect(find.byType(GradusModuleBody), findsNothing);
    expect(rootNavigatorKey.currentState!.canPop(), isFalse);
  });

  testWidgets('another account closes an open module', (tester) async {
    final auth = _Auth();
    await _openGradus(tester, auth);

    auth.become('u2');
    await _settle(tester);

    expect(find.byType(GradusModuleBody), findsNothing);
  });

  testWidgets('a change for the same account keeps it open', (tester) async {
    final auth = _Auth();
    final cancelled = <int>[];
    final upcoming = await _openGradus(tester, auth, cancelled: cancelled);

    auth.become('u1');
    await _settle(tester);

    expect(find.byType(GradusModuleBody), findsOneWidget);
    expect(upcoming.upcoming('u1'), hasLength(1));
    expect(cancelled, isEmpty);
  });

  // a forced logout reaches the app only as a change of account
  testWidgets('a forced logout cancels the reminders of that account', (
    tester,
  ) async {
    final auth = _Auth();
    final cancelled = <int>[];
    final upcoming = await _openGradus(tester, auth, cancelled: cancelled);

    auth.become(null);
    await _settle(tester);

    expect(cancelled, [UpcomingStore.notificationIdOf('clavis:u1')]);
    expect(upcoming.upcoming('u1'), isEmpty);
    expect(upcoming.upcoming('u2'), hasLength(1));
  });
}
