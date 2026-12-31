import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/app/auth_gate.dart';
import 'package:numer_app/app/launch/launch_controller.dart';
import 'package:numer_app/app/launch/launch_host.dart';
import 'package:numer_app/app/launch/launch_scope.dart';
import 'package:numer_app/app/loading_guard.dart';
import 'package:numer_app/core/config/app_config_service.dart';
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
  String? get displayName => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// a signed-in account whose profile arrives only when the test says so
class _Auth extends ChangeNotifier implements AuthController {
  @override
  bool get allowsReviewer => false;

  String? uid = 'loader';
  bool syncReady = true;
  bool endsOnCheck = false;
  bool isForcedOut = false;
  var retries = 0;
  var sessionChecks = 0;
  AuthErrorKind? _ended;

  @override
  Map<String, dynamic>? profile;

  @override
  bool profileFailed = false;

  @override
  User? get currentUser => uid == null ? null : _User(uid!);

  @override
  bool get isInitialized => true;

  @override
  bool get isSyncReady => syncReady;

  @override
  bool get isProfileReady => profile != null || profileFailed;

  @override
  bool get isBootstrapping => false;

  @override
  bool get isSigningOut => false;

  @override
  bool get isBusy => false;

  @override
  bool get preparationFailed => false;

  @override
  bool get wasForcedLoggedOut => isForcedOut;

  @override
  void clearForcedLogoutFlag() {
    isForcedOut = false;
    notifyListeners();
  }

  @override
  bool consumeAccountDeletedMessage() => false;

  @override
  AuthErrorKind? consumeSessionEndedReason() {
    final reason = _ended;
    _ended = null;
    return reason;
  }

  @override
  Future<bool> endIfSessionInvalid(Future<void> Function() signOut) async {
    sessionChecks++;
    if (!endsOnCheck) return false;
    _ended = AuthErrorKind.sessionExpired;
    await signOut();
    return true;
  }

  @override
  Future<void> retryLoading() async => retries++;

  @override
  Future<void> signOut() async {
    uid = null;
    notifyListeners();
  }

  void arrive(Map<String, dynamic> next) {
    syncReady = true;
    profile = next;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Sync extends ChangeNotifier implements SyncService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _State extends AppState {
  @override
  Future<void> load({bool force = false}) async {}
}

const _completeProfile = <String, dynamic>{
  'profileName': 'Aru',
  'profileComplete': true,
  'onboardingCompleted': true,
};

final _failed = find.text('Could not load your profile.');

// long enough for the rise and the leaving water
Future<void> playTide(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory directory;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('auth_gate_loading');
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

  Future<void> pumpGate(
    WidgetTester tester,
    _Auth auth, {
    bool launching = false,
    Locale locale = const Locale('en'),
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.runAsync(() => Storage.configureForUser(auth.uid!));
    final theme = NumerTheme.build(
      seed: Colors.indigo,
      brightness: Brightness.light,
    );
    final gate = MultiProvider(
      providers: [
        ChangeNotifierProvider<AppConfigService>(
          create: (_) =>
              AppConfigService(prefs: prefs, fetch: () async => null, build: 1),
        ),
        ChangeNotifierProvider<UpcomingStore>(
          create: (_) => UpcomingStore(prefs, cancelNotification: (_) async {}),
        ),
        ChangeNotifierProvider<AppState>(create: (_) => _State()),
        ChangeNotifierProvider<AuthController>.value(value: auth),
        ChangeNotifierProvider<SyncService>(create: (_) => _Sync()),
      ],
      child: MaterialApp(
        theme: theme,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const AuthGate(),
      ),
    );
    await tester.pumpWidget(
      launching
          ? LaunchHost(
              splash: Colors.white,
              scheme: theme.colorScheme,
              child: gate,
            )
          : gate,
    );
    await tester.pump();
  }

  testWidgets('a profile that never arrives ends in retry and sign out', (
    tester,
  ) async {
    final auth = _Auth();
    await pumpGate(tester, auth);

    await tester.pump(loadingStallLimit - const Duration(seconds: 1));
    expect(_failed, findsNothing);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 300));
    expect(_failed, findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Retry'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Sign out'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(auth.retries, 1);
    expect(_failed, findsNothing);

    await tester.pump(loadingStallLimit);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Sign out'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(AuthScreen), findsOneWidget);
  });

  testWidgets('a refused profile listener shows the error at once', (
    tester,
  ) async {
    final auth = _Auth()..profileFailed = true;
    await pumpGate(tester, auth);
    await tester.pump(const Duration(milliseconds: 300));

    expect(_failed, findsOneWidget);
  });

  testWidgets('a refused saved sign-in lands on sign-in with the reason', (
    tester,
  ) async {
    final auth = _Auth()..endsOnCheck = true;
    await pumpGate(tester, auth);
    final upcoming = tester
        .element(find.byType(AuthGate))
        .read<UpcomingStore>();
    await upcoming.put(
      'loader',
      UpcomingItem(
        id: 'clavis:loader',
        moduleId: 'clavis',
        kind: UpcomingKind.pianoBooking,
        title: 'Piano room',
        startsAt: DateTime.utc(2100),
        route: '/module/clavis',
      ),
    );

    await tester.pump(loadingSlowAfter);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(auth.sessionChecks, 1);
    expect(upcoming.upcoming('loader'), isEmpty);
    expect(find.byType(AuthScreen), findsOneWidget);
    expect(
      find.text('Your sign-in has expired. Sign in again.'),
      findsOneWidget,
    );
  });

  testWidgets('a slow but valid first load still reaches the account', (
    tester,
  ) async {
    final auth = _Auth()..syncReady = false;
    await pumpGate(tester, auth);

    await tester.pump(const Duration(seconds: 40));
    expect(_failed, findsNothing);
    expect(auth.sessionChecks, 1);
    expect(auth.uid, 'loader');

    auth.arrive(_completeProfile);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(TermsScreen), findsOneWidget);
    expect(_failed, findsNothing);
  });

  LaunchController launchOf(WidgetTester tester) =>
      LaunchScope.read(tester.element(find.byType(AuthGate)))!;

  testWidgets('a stalled wait ends the launch picture and can be retried', (
    tester,
  ) async {
    final auth = _Auth();
    await pumpGate(tester, auth, launching: true);
    await tester.pump(loadingStallLimit - const Duration(seconds: 1));
    expect(launchOf(tester).stage.value, LaunchStage.covered);
    expect(auth.sessionChecks, 1);

    await tester.pump(const Duration(seconds: 1));
    await playTide(tester);
    await tester.tap(find.text('Retry'));
    expect(_failed, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    expect(auth.retries, 1);
    expect(launchOf(tester).isOver, isTrue);
  });

  testWidgets('sign-in and the terms follow the whole tide', (tester) async {
    for (final signedIn in [false, true]) {
      final auth = _Auth();
      await pumpGate(tester, auth, launching: true);
      await tester.pump(const Duration(milliseconds: 600));
      if (signedIn) {
        auth.arrive(_completeProfile);
      } else {
        await auth.signOut();
      }
      await tester.pump();
      await playTide(tester);
      expect(find.byType(signedIn ? TermsScreen : AuthScreen), findsOneWidget);
      expect(launchOf(tester).isOver, isTrue);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('sign-in fades into the loader without a black flash', (
    tester,
  ) async {
    final auth = _Auth();
    await pumpGate(tester, auth, launching: true);
    await tester.pump(const Duration(milliseconds: 600));
    await auth.signOut();
    await tester.pump();
    await playTide(tester);
    expect(launchOf(tester).isOver, isTrue);

    auth.uid = 'loader';
    auth.arrive({});
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.byType(AuthScreen), findsOneWidget);
    final behind = tester.widget<ColoredBox>(
      find
          .descendant(
            of: find.byType(AuthGate),
            matching: find.byType(ColoredBox),
          )
          .first,
    );
    final context = tester.element(find.byType(AuthGate));
    expect(behind.color, Theme.of(context).colorScheme.surface);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(AuthScreen), findsNothing);
  });

  testWidgets('only a setup finished in this run starts the long picture', (
    tester,
  ) async {
    for (final finishedHere in [true, false]) {
      final auth = _Auth()..profile = {'termsVersion': currentTermsVersion};
      await pumpGate(tester, auth, launching: true);
      await playTide(tester);
      final launch = launchOf(tester);
      expect(find.byType(ProfileSetupScreen), findsOneWidget);
      expect(launch.isOver, isTrue);

      tester.element(find.byType(AuthGate)).read<AppState>().profileComplete =
          finishedHere;
      auth.arrive({..._completeProfile, 'termsVersion': currentTermsVersion});
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(launch.isFirstRun, finishedHere);
      expect(launch.isOver, !finishedHere);
      if (finishedHere) {
        expect(find.byType(CircularProgressIndicator), findsNothing);
      }
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('an account of an older version is never sent to the setup', (
    tester,
  ) async {
    // 1.0.3 writes both for every account and leaves them when a name was given
    for (final profile in <Map<String, dynamic>>[
      {'profileName': 'Aru', 'profileComplete': false, 'isNewUser': true},
      {'profileName': 'Aru', 'isNewUser': true},
      {'displayName': 'Aru'},
      {..._completeProfile, 'setupPending': true},
    ]) {
      final auth = _Auth()
        ..profile = {...profile, 'termsVersion': currentTermsVersion};
      await pumpGate(tester, auth);
      expect(find.byType(ProfileSetupScreen), findsNothing);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a setup left in the middle is shown again and can be left', (
    tester,
  ) async {
    final auth = _Auth()
      ..profile = {
        'profileName': 'Aru',
        'profileComplete': false,
        'setupPending': true,
        'termsVersion': currentTermsVersion,
      };
    // the character never stands still
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await pumpGate(tester, auth);
    await settle();
    expect(find.byType(ProfileSetupScreen), findsOneWidget);
    expect(find.text('Aru'), findsOneWidget);

    await tester.tap(find.byTooltip('Sign out'));
    await settle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await settle();
    expect(find.byType(AuthScreen), findsOneWidget);
  });

  testWidgets('a sign-out by another device is explained in the own language', (
    tester,
  ) async {
    for (final locale in AppLocalizations.supportedLocales) {
      final auth = _Auth();
      await pumpGate(tester, auth, locale: locale);
      auth.isForcedOut = true;
      await auth.signOut();
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      final text = lookupAppLocalizations(locale).authSignedOutElsewhere;
      expect(find.text(text), findsOneWidget);
      expect(auth.isForcedOut, isFalse);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpWidget(const SizedBox());
    }
  });
}
