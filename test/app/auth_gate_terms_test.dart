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

import '../shared/sheet_focus_harness.dart';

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
  @override
  bool get allowsReviewer => false;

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

Future<void> _toLastStep(WidgetTester tester) async {
  for (var step = 0; step < 2; step++) {
    await tester.tap(find.byTooltip('Next'));
    await tester.pumpAndSettle();
  }
}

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
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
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

  testWidgets('a fresh account gets the terms inside its profile setup', (
    tester,
  ) async {
    stopMotion(tester);
    await pumpGate(tester, _Auth('fresh', _newProfile));
    await _toLastStep(tester);

    expect(find.byType(TermsScreen), findsNothing);
    expect(find.byType(TermsChecks), findsOneWidget);
  });

  testWidgets(
    'profile setup is finished only with both ticks, which are kept',
    (tester) async {
      stopMotion(tester);
      await pumpGate(tester, _Auth('ticks', _newProfile));
      await _toLastStep(tester);
      final finish = find.widgetWithText(FilledButton, 'Finish setup');
      bool canFinish() => tester.widget<FilledButton>(finish).onPressed != null;
      expect(canFinish(), isFalse);
      expect(
        tester.getSemantics(
          find.bySemanticsLabel('I agree to the terms of use'),
        ),
        matchesSemantics(
          label: 'I agree to the terms of use',
          hasCheckedState: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );

      await tester.tap(find.byIcon(Icons.circle_outlined).first);
      await tester.pumpAndSettle();
      expect(canFinish(), isFalse);

      await tester.tap(find.byIcon(Icons.circle_outlined));
      await tester.pumpAndSettle();
      expect(canFinish(), isTrue);
      expect(LocalDatabase.instance.userDocOrNull?.termsVersion, isNull);

      await tester.runAsync(() async {
        await tester.tap(finish);
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pump(const Duration(seconds: 3));

      final saved = LocalDatabase.instance.userDocOrNull!;
      expect(saved.termsVersion, currentTermsVersion);
      expect(saved.profileComplete, isTrue);
    },
  );

  testWidgets('an account that ticked them on another device is not asked', (
    tester,
  ) async {
    stopMotion(tester);
    await pumpGate(
      tester,
      _Auth('ticked', {..._newProfile, 'termsVersion': currentTermsVersion}),
    );

    await _toLastStep(tester);
    expect(find.byType(ProfileSetupScreen), findsOneWidget);
    expect(find.byType(TermsChecks), findsNothing);
  });

  testWidgets('a link in the profile setup opens the terms without a tick', (
    tester,
  ) async {
    stopMotion(tester);
    await pumpGate(tester, _Auth('reads', _newProfile));
    await _toLastStep(tester);

    await tester.runAsync(() async {
      await tester.tapOnText(find.textRange.ofSubstring('terms of use'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();

    expect(find.text('Reporting and blocking'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsNothing);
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
