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

Future<void> _openGradus(WidgetTester tester, _Auth auth) async {
  SharedPreferences.setMockInitialValues({});
  final config = AppConfigService(
    prefs: await SharedPreferences.getInstance(),
    fetch: () async => null,
    build: 1,
  );
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<CrashReporter>.value(value: NoopCrashReporter()),
        ChangeNotifierProvider<AppConfigService>.value(value: config),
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
}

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
    await _openGradus(tester, auth);

    auth.become('u1');
    await _settle(tester);

    expect(find.byType(GradusModuleBody), findsOneWidget);
  });
}
