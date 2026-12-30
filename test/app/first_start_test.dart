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
import 'package:numer_app/app/shell/app_shell.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/core/data/user_language.dart';
import 'package:numer_app/features/account/monster/monster_index.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/auth/data/local_user_data.dart';
import 'package:numer_app/features/auth/data/profile_document.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/home/home.dart';
import 'package:numer_app/app/tour/tour_layer.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/data/recording_firestore.dart';
import '../features/auth/auth_preparation_fakes.dart';
import 'shell/shell_fakes.dart';

const _uid = 'fresh';

// a verified account whose profile is what the server was sent
class _Auth extends ChangeNotifier implements AuthController {
  _Auth(this._remote);

  final Map<String, dynamic> _remote;
  Map<String, dynamic>? _local;

  @override
  Map<String, dynamic>? get profile => {..._remote, ...?_local};
  @override
  User? get currentUser => FakeUser(_uid);
  @override
  bool get isInitialized => true;
  @override
  bool get isSyncReady => true;
  @override
  bool get isProfileReady => true;
  @override
  bool get profileFailed => false;
  @override
  bool get isBootstrapping => false;
  @override
  bool get isBusy => false;
  @override
  bool get preparationFailed => false;
  @override
  bool get wasForcedLoggedOut => false;

  @override
  void applyLocalProfile(String name) {
    _local = completedProfile(name);
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _State extends AppState {
  @override
  bool get isLoaded => true;
  @override
  bool get isHydrated => true;
  @override
  Future<void> load({bool force = false}) async {}
  @override
  Future<void> applyRemoteProfile(Map<String, dynamic>? data) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory directory;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('first_start');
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

  testWidgets('a new account goes through setup and picture to the tour', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 1200);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final server = RecordingFirestore();
    await tester.runAsync(() async {
      await Storage.configureForUser(_uid);
      await ensureProfileDocument(server, FakeUser(_uid));
      // the shell would start this write in the fake time of the test, where it never ends
      await saveUserLanguage(_uid, 'en');
    });
    final auth = _Auth(server.writesTo('users/$_uid').single.data!);
    final state = _State();

    Future<void> run(int frames) async {
      for (var i = 0; i < frames; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    // what is saved goes to the disk in real time
    Future<void> press(String label) => tester.runAsync(() async {
      await tester.tap(find.widgetWithText(FilledButton, label));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });

    final theme = NumerTheme.build(
      seed: Colors.indigo,
      brightness: Brightness.light,
    );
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
          ChangeNotifierProvider<AuthController>.value(value: auth),
          ChangeNotifierProvider<AppState>.value(value: state),
          Provider<GroupInvites>.value(value: const GroupInvites()),
          ...shellProviders(prefs),
        ],
        child: LaunchHost(
          splash: Colors.white,
          scheme: theme.colorScheme,
          child: MaterialApp(
            theme: theme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const AuthGate(),
          ),
        ),
      ),
    );

    await run(20);
    expect(find.byType(ProfileSetupScreen), findsOneWidget);
    expect(find.text('Aru'), findsOneWidget);
    expect(find.text('Generate'), findsOneWidget);
    expect(find.text('Personal goal'), findsNothing);
    for (var steps = 0; steps < 2; steps++) {
      await tester.tap(find.byTooltip('Next'));
      await run(10);
    }
    for (var ticks = 0; ticks < 2; ticks++) {
      await tester.tap(find.byIcon(Icons.circle_outlined).first);
      await run(10);
    }
    await press('Finish setup');
    await run(3);

    final launch = LaunchScope.read(tester.element(find.byType(AuthGate)))!;
    expect(launch.isFirstRun, isTrue);
    expect(launch.isOver, isFalse);
    final saved = LocalDatabase.instance.userDocOrNull!;
    expect(saved.profileName, 'Aru');
    expect(saved.profileComplete, isTrue);
    expect(saved.avatarIndex, greaterThanOrEqualTo(monsterOffset));

    await run(100);
    expect(launch.stage.value, LaunchStage.over);
    expect(find.byType(AppShell), findsOneWidget);
    expect(HomeLayoutStore(prefs).isTourDue(_uid), isTrue);
    expect(find.byType(TourLayer), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
