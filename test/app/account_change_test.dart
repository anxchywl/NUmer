import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/app/modules/open_module.dart';
import 'package:numer_app/app/numer_app.dart';
import 'package:numer_app/app/routes.dart';
import 'package:numer_app/app/update_required_screen.dart';
import 'package:numer_app/core/app_icon/app_icon.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/links/invite_inbox.dart';
import 'package:numer_app/core/links/link_receiver.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/core/notifications/notification_payload.dart';
import 'package:numer_app/core/notifications/notification_taps.dart';
import 'package:numer_app/core/observability/crash_reporter.dart';
import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/gradus/gradus_fakes.dart';

class _ModuleBody extends StatelessWidget {
  const _ModuleBody();

  @override
  Widget build(BuildContext context) => const SizedBox();
}

final _module = ModuleDescriptor(
  id: 'any',
  title: (_) => 'Any',
  subtitle: (_) => 'Any',
  icon: Icons.circle,
  section: ModuleSection.campus,
  flagId: 'any',
  builder: (_) => const NumerModuleScaffold(title: 'Any', body: _ModuleBody()),
);

class _State extends FakeGradusState {
  @override
  ThemeMode get effectiveThemeMode => ThemeMode.light;

  @override
  Locale? get locale => const Locale('en');

  @override
  bool get isLoaded => true;

  @override
  Color get accentColor => Colors.indigo;

  @override
  Future<void> loadThemeMode() async {}

  int dayChecks = 0;

  @override
  void refreshDay() => dayChecks++;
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
  _Auth({this.uid = 'u1'});

  String? uid;
  bool _initialized = false;

  // initialized only while listeners run, so the gate keeps showing its loader
  void become(String? next) {
    uid = next;
    _initialized = true;
    notifyListeners();
    _initialized = false;
  }

  @override
  User? get currentUser => uid == null ? null : _User(uid!);

  @override
  bool get isInitialized => _initialized;

  @override
  bool get isSyncReady => false;

  @override
  bool get isBootstrapping => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<UpcomingStore> _pumpApp(
  WidgetTester tester,
  _Auth auth, {
  List<int>? cancelled,
  Future<Map<String, dynamic>?> Function()? fetch,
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
    fetch: fetch ?? () async => null,
    build: 1,
  );
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<CrashReporter>.value(value: NoopCrashReporter()),
        ChangeNotifierProvider<AppConfigService>.value(value: config),
        ChangeNotifierProvider<UpcomingStore>.value(value: upcoming),
        ChangeNotifierProvider<AppIcon>(create: (_) => AppIcon(prefs)),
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
  return upcoming;
}

Future<UpcomingStore> _openAny(
  WidgetTester tester,
  _Auth auth, {
  List<int>? cancelled,
}) async {
  final upcoming = await _pumpApp(tester, auth, cancelled: cancelled);
  openModule(rootNavigatorKey.currentContext!, _module);
  await _settle(tester);
  expect(find.byType(_ModuleBody), findsOneWidget);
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
  tearDown(NotificationTaps.instance.clear);
  tearDown(InviteInbox.instance.clear);
  tearDown(() => LinkReceiver.stop(TestWidgetsFlutterBinding.instance));

  testWidgets(
    'the root checks the launcher on the first hide without a settings visit',
    (tester) async {
      final calls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('numer/app_icon'),
        (call) async {
          calls.add(call);
          return null;
        },
      );
      await _pumpApp(tester, _Auth());
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      expect(calls, isEmpty);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      expect(calls.single.method, 'wear');
      expect(calls.single.arguments, 'icon_2f46ff');
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('coming back to the app checks for a new day', (tester) async {
    await _pumpApp(tester, _Auth());
    final state = rootNavigatorKey.currentContext!.read<AppState>() as _State;
    for (final to in [AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(to);
    }
    expect(state.dayChecks, 1);
  });

  testWidgets('signing out closes an open module', (tester) async {
    final auth = _Auth();
    await _openAny(tester, auth);

    auth.become(null);
    await _settle(tester);

    expect(find.byType(_ModuleBody), findsNothing);
    expect(rootNavigatorKey.currentState!.canPop(), isFalse);
  });

  testWidgets('another account closes an open module', (tester) async {
    final auth = _Auth();
    await _openAny(tester, auth);

    auth.become('u2');
    await _settle(tester);

    expect(find.byType(_ModuleBody), findsNothing);
  });

  testWidgets('a required update closes an open module', (tester) async {
    var minimum = 1;
    await _pumpApp(
      tester,
      _Auth(),
      fetch: () async => {'minSupportedBuild': minimum},
    );
    final context = rootNavigatorKey.currentContext!;
    openModule(context, _module);
    await _settle(tester);
    expect(find.byType(_ModuleBody), findsOneWidget);

    minimum = 2;
    await context.read<AppConfigService>().refresh(force: true);
    await _settle(tester);

    expect(find.byType(_ModuleBody), findsNothing);
    expect(find.byType(UpdateRequiredScreen), findsOneWidget);
  });

  testWidgets('a change for the same account keeps it open', (tester) async {
    final auth = _Auth();
    final cancelled = <int>[];
    final upcoming = await _openAny(tester, auth, cancelled: cancelled);

    auth.become('u1');
    await _settle(tester);

    expect(find.byType(_ModuleBody), findsOneWidget);
    expect(upcoming.upcoming('u1'), hasLength(1));
    expect(cancelled, isEmpty);
  });

  testWidgets('the tap that launched the app survives the session restore', (
    tester,
  ) async {
    final auth = _Auth(uid: null);
    await _pumpApp(tester, auth);
    NotificationTaps.instance.add(const NotificationPayload(routeTabStudy));

    auth.become('u1');
    await _settle(tester);

    expect(
      NotificationTaps.instance.take(),
      const NotificationPayload(routeTabStudy),
    );
  });

  for (final (name, next) in [
    ('another account', 'u2'),
    ('signed out', null),
  ]) {
    testWidgets('a change to $name drops the waiting tap', (tester) async {
      final auth = _Auth();
      await _pumpApp(tester, auth);
      NotificationTaps.instance.add(const NotificationPayload(routeTabStudy));

      auth.become(next);
      await _settle(tester);

      expect(NotificationTaps.instance.take(), isNull);
    });
  }

  testWidgets('a tap queued while signed out is dropped at sign in', (
    tester,
  ) async {
    final auth = _Auth(uid: null);
    await _pumpApp(tester, auth);
    auth.become(null);
    NotificationTaps.instance.add(
      const NotificationPayload(routeTabGroups, {'uid': 'u1'}),
    );

    auth.become('u2');
    await _settle(tester);

    expect(NotificationTaps.instance.take(), isNull);
  });

  testWidgets('a tap queued after signing out is dropped at sign in', (
    tester,
  ) async {
    final auth = _Auth();
    await _pumpApp(tester, auth);
    auth.become(null);
    await _settle(tester);
    NotificationTaps.instance.add(
      const NotificationPayload(routeTabGroups, {'uid': 'u1'}),
    );

    auth.become('u2');
    await _settle(tester);

    expect(NotificationTaps.instance.take(), isNull);
  });

  // a forced logout reaches the app only as a change of account
  testWidgets('a forced logout cancels the reminders of that account', (
    tester,
  ) async {
    final auth = _Auth();
    final cancelled = <int>[];
    final upcoming = await _openAny(tester, auth, cancelled: cancelled);

    auth.become(null);
    await _settle(tester);

    expect(cancelled, UpcomingStore.notificationIdsOf('clavis:u1'));
    expect(upcoming.upcoming('u1'), isEmpty);
    expect(upcoming.upcoming('u2'), hasLength(1));
  });

  Future<void> openLink(WidgetTester tester, String link) async {
    await tester.binding.handlePushRoute(link);
    await _settle(tester);
  }

  testWidgets('a link waits for the shell and is no page', (tester) async {
    LinkReceiver.start(tester.binding);
    await _pumpApp(tester, _Auth());
    await openLink(tester, 'https://numer.web.app/g/k7Qm2XpA');
    await openLink(tester, 'https://numer.web.app/other');

    expect(tester.takeException(), isNull);
    expect(rootNavigatorKey.currentState!.canPop(), isFalse);
    expect(InviteInbox.instance.take(), 'k7Qm2XpA');
  });

  testWidgets('a link can start the app', (tester) async {
    tester.platformDispatcher.defaultRouteNameTestValue =
        'https://numer.web.app/g/k7Qm2XpA';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
    LinkReceiver.start(tester.binding);
    await _pumpApp(tester, _Auth());

    expect(tester.takeException(), isNull);
    expect(rootNavigatorKey.currentState!.canPop(), isFalse);
    expect(InviteInbox.instance.take(), 'k7Qm2XpA');
  });

  testWidgets('an invite survives signing in but not a change of account', (
    tester,
  ) async {
    final auth = _Auth(uid: null);
    await _pumpApp(tester, auth);
    InviteInbox.instance.add('k7Qm2XpA');
    auth.become(null);
    await _settle(tester);
    expect(find.text('Sign in to open your invite'), findsOneWidget);

    auth.become('u1');
    await _settle(tester);
    expect(InviteInbox.instance.hasPending, isTrue);

    auth.become('u2');
    await _settle(tester);
    expect(InviteInbox.instance.hasPending, isFalse);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a link reaches the inbox before the app is ready', (
    tester,
  ) async {
    LinkReceiver.start(tester.binding);
    await tester.pumpWidget(
      MaterialApp(builder: (_, _) => const SizedBox.shrink()),
    );
    await openLink(tester, 'numer://g/k7Qm2XpA');

    expect(tester.takeException(), isNull);
    expect(InviteInbox.instance.take(), 'k7Qm2XpA');
  });

  for (final (next, isKept) in [('u1', true), ('u2', false)]) {
    testWidgets('an invite waiting at a sign out is there for $next: '
        '$isKept', (tester) async {
      final auth = _Auth();
      await _pumpApp(tester, auth);
      InviteInbox.instance.add('k7Qm2XpA');
      auth.become(null);
      await _settle(tester);
      expect(find.text('Sign in to open your invite'), findsOneWidget);

      auth.become(next);
      await _settle(tester);
      expect(InviteInbox.instance.hasPending, isKept);
      await tester.pump(const Duration(seconds: 6));
    });
  }

  testWidgets('an invite opened after a sign out is for whoever signs in', (
    tester,
  ) async {
    final auth = _Auth();
    await _pumpApp(tester, auth);
    auth.become(null);
    await _settle(tester);
    InviteInbox.instance.add('k7Qm2XpA');
    auth.become('u2');
    await _settle(tester);
    expect(InviteInbox.instance.hasPending, isTrue);
  });
}
