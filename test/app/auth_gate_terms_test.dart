import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/app/auth_gate.dart';
import 'package:numer_app/app/shell/app_shell.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/terms/terms.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _User implements User {
  _User(this.uid);

  @override
  final String uid;

  @override
  String? get displayName => 'Aru';

  @override
  String? get email => 'a@x.test';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// a signed-in, verified account whose data is already prepared
class _Auth extends ChangeNotifier implements AuthController {
  _Auth(this.uid, this.profile);

  String? uid;
  var signOuts = 0;

  @override
  Map<String, dynamic>? profile;

  @override
  User? get currentUser => uid == null ? null : _User(uid!);

  @override
  bool get isInitialized => true;

  @override
  bool get isSyncReady => true;

  @override
  bool get isProfileReady => true;

  @override
  bool get isBootstrapping => false;

  @override
  bool get isBusy => false;

  @override
  bool get requiresEmailVerification => false;

  @override
  bool get preparationFailed => false;

  @override
  bool get wasForcedLoggedOut => false;

  @override
  bool consumeAccountDeletedMessage() => false;

  @override
  AuthErrorKind? consumeSessionEndedReason() => null;

  @override
  bool get profileFailed => false;

  @override
  Future<void> signOut() async {
    signOuts++;
    uid = null;
    notifyListeners();
  }

  void signInAgain(String next) {
    uid = next;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Sync extends ChangeNotifier implements SyncService {
  var pushes = 0;

  @override
  Future<void> pushNow() async => pushes++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _State extends AppState {
  var loads = 0;
  var resets = 0;

  @override
  Future<void> load({bool force = false}) async => loads++;

  @override
  void reset() {
    resets++;
    super.reset();
  }
}

const _newProfile = <String, dynamic>{'profileComplete': false};
const _completeProfile = <String, dynamic>{
  'profileName': 'Aru',
  'profileComplete': true,
  'onboardingCompleted': true,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory directory;
  late _State state;
  late _Sync sync;
  late UpcomingStore upcoming;
  late List<int> cancelled;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('auth_gate_terms');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => directory.path,
        );
  });

  tearDownAll(() async {
    await Storage.closeForSignOut();
    await directory.delete(recursive: true);
  });

  Future<void> pumpGate(WidgetTester tester, _Auth auth) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    cancelled = [];
    upcoming = UpcomingStore(
      prefs,
      cancelNotification: (id) async => cancelled.add(id),
    );
    state = _State();
    sync = _Sync();
    await tester.runAsync(() => Storage.configureForUser(auth.uid!));
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AppConfigService>(
            create: (_) => AppConfigService(
              prefs: prefs,
              fetch: () async => null,
              build: 1,
            ),
          ),
          ChangeNotifierProvider<UpcomingStore>.value(value: upcoming),
          ChangeNotifierProvider<AppState>.value(value: state),
          ChangeNotifierProvider<AuthController>.value(value: auth),
          ChangeNotifierProvider<SyncService>.value(value: sync),
        ],
        child: MaterialApp(
          theme: NumerTheme.build(
            seed: Colors.indigo,
            brightness: Brightness.light,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AuthGate(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a fresh account sees the terms, not profile setup', (
    tester,
  ) async {
    await pumpGate(tester, _Auth('fresh', _newProfile));

    expect(find.byType(TermsScreen), findsOneWidget);
    expect(find.byType(ProfileSetupScreen), findsNothing);
  });

  testWidgets('a complete profile sees the terms, not the shell', (
    tester,
  ) async {
    await pumpGate(tester, _Auth('complete', _completeProfile));

    expect(find.byType(TermsScreen), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);
    expect(state.loads, 0);
  });

  testWidgets('accepting saves, pushes and lets the app load', (tester) async {
    await pumpGate(tester, _Auth('accepts', _completeProfile));

    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(FilledButton, 'Accept'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    // the loader behind the terms never settles
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(TermsScreen), findsNothing);
    expect(sync.pushes, 1);
    expect(state.loads, greaterThan(0));
  });

  testWidgets('declining signs out, clears the account and keeps it out', (
    tester,
  ) async {
    final auth = _Auth('declines', _completeProfile);
    await pumpGate(tester, auth);
    await upcoming.put(
      'declines',
      UpcomingItem(
        id: 'clavis:declines',
        moduleId: 'clavis',
        kind: UpcomingKind.pianoBooking,
        title: 'Piano room',
        startsAt: DateTime.utc(2100),
        route: '/module/clavis',
      ),
    );

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(auth.signOuts, 1);
    expect(state.resets, 1);
    expect(upcoming.upcoming('declines'), isEmpty);
    expect(cancelled, UpcomingStore.notificationIdsOf('clavis:declines'));
    expect(find.byType(AuthScreen), findsOneWidget);
    expect(LocalDatabase.instance.userDocOrNull?.termsVersion, isNull);

    auth.signInAgain('declines');
    await tester.pumpAndSettle();

    expect(find.byType(TermsScreen), findsOneWidget);
    expect(state.loads, 0);
  });
}
