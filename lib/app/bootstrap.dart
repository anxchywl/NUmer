import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:numer_app/app/campus_reminders.dart';
import 'package:numer_app/app/crash_hooks.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/app/app_theme.dart';
import 'package:numer_app/app/launch/launch_host.dart';
import 'package:numer_app/app/launch/launch_scope.dart';
import 'package:numer_app/app/numer_app.dart';
import 'package:numer_app/app/shell/shell_tabs.dart';
import 'package:numer_app/core/app_icon/app_icon.dart';
import 'package:numer_app/core/navigation/tab_order.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:numer_app/core/firebase_options.dart';
import 'package:numer_app/core/feedback/touch_feedback.dart';
import 'package:numer_app/core/identity/id_token_provider.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/links/link_receiver.dart';
import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/core/notifications/notification_permission.dart';
import 'package:numer_app/core/notifications/notifications.dart';
import 'package:numer_app/core/notifications/push_taps.dart';
import 'package:numer_app/core/notifications/recording_notification_service.dart';
import 'package:numer_app/core/observability/crash_reporter.dart';
import 'package:numer_app/core/startup_metrics.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/core/modules/module_shots.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/events/events.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/features/home/home.dart';
import 'package:numer_app/features/muto/muto.dart';
import 'package:numer_app/app/launch/loading_screen.dart';

// the native splash screens use the same two colours
const _splashLight = Color(0xFFFFFFFF);
const _splashDark = Color(0xFF121212);
const _defaultAccent = Colors.blueAccent;

const _launchAccentKey = 'launch_accent_v1';

// activates firebase app check, skipped on web, emulator and non-release builds
Future<void> _activateAppCheck({required bool useEmulator}) async {
  if (useEmulator || kIsWeb) return;

  final enableAppCheck =
      kReleaseMode ||
      const bool.fromEnvironment('ENABLE_APPCHECK', defaultValue: false);
  if (!enableAppCheck) {
    return;
  }

  // Use debug provider in non-release builds.
  final useDebugProvider = !kReleaseMode;

  if (useDebugProvider) {
    debugPrint('AppCheck: Using Debug Provider');
  } else {
    debugPrint('AppCheck: Using Production Provider');
  }

  await FirebaseAppCheck.instance.activate(
    providerAndroid: useDebugProvider
        ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
    providerApple: useDebugProvider
        ? const AppleDebugProvider()
        : const AppleAppAttestProvider(),
  );
}

// app entrypoint, preloads the stored theme then mounts the bootstrap widget
const _useEmulator = bool.fromEnvironment('USE_FIRESTORE_EMULATOR');

Future<void> startApp() async {
  LinkReceiver.start(WidgetsFlutterBinding.ensureInitialized());
  StartupMetrics.markAppStart();

  // resolve the theme before the first frame to avoid a flash
  final (prefs, packageInfo) = await (
    SharedPreferences.getInstance(),
    PackageInfo.fromPlatform(),
  ).wait;
  final storedTheme = prefs.getString(AppState.kThemePrefsKey);
  final initialTheme = _parseThemeMode(storedTheme);
  AppState.setInitialThemeMode(initialTheme);

  if (_useEmulator && kReleaseMode && appEnv == 'production') {
    throw StateError(
      'USE_FIRESTORE_EMULATOR is refused in a production release build',
    );
  }
  // resolved before runApp because the loading shell hides init errors
  final firebaseOptions = DefaultFirebaseOptions.currentPlatform;
  // crashlytics has no web implementation
  final crashReporter = kReleaseMode && !kIsWeb
      ? FirebaseCrashReporter()
      : NoopCrashReporter();
  final initFuture = _initializeApp(
    firebaseOptions: firebaseOptions,
    useEmulator: _useEmulator,
    crashReporter: crashReporter,
  );

  runApp(
    NumerBootstrapApp(
      initFuture: initFuture,
      initialTheme: initialTheme,
      prefs: prefs,
      appBuild: int.tryParse(packageInfo.buildNumber) ?? 0,
      crashReporter: crashReporter,
    ),
  );
}

Future<Map<String, dynamic>?> _fetchAppConfig() async {
  // a firestore cache fallback would count as a fresh read
  final snapshot = await FirebaseFirestore.instance
      .doc('config/app')
      .get(const GetOptions(source: Source.server));
  return snapshot.data();
}

// converts a stored preference string into a thememode
ThemeMode _parseThemeMode(String? value) {
  switch (value) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    default:
      return ThemeMode.system;
  }
}

// one-time firebase and hive bootstrap that runs before the app is usable
Future<void> _initializeApp({
  required FirebaseOptions firebaseOptions,
  required bool useEmulator,
  required CrashReporter crashReporter,
}) async {
  await Firebase.initializeApp(options: firebaseOptions);

  // auth accepts the emulator only before its first use
  if (useEmulator) {
    await FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
  }

  // outside release the hooks would only hide uncaught errors from the console
  await startCrashReporting(crashReporter, installHooks: kReleaseMode);

  if (!kIsWeb) {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
    );
  }

  // Ensure local storage is scoped as early as possible for restored sessions.
  final cachedUser = FirebaseAuth.instance.currentUser;
  if (cachedUser != null) {
    try {
      await Storage.configureForUser(cachedUser.uid);
    } catch (error, stack) {
      // sign-in preparation opens the boxes again and shows its own error
      crashReporter.recordError(error, stack);
    }
  }

  await _activateAppCheck(useEmulator: useEmulator);

  if (useEmulator) {
    FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);
    FirebaseFunctions.instance.useFunctionsEmulator('localhost', 5001);
  }

  await LocalDatabase.instance.initCore();
  Notifs.crashReporter = crashReporter;
  await Notifs.init();
  // not awaited, the tap queue accepts a launch message that arrives late
  unawaited(startPushTaps());
  await RecordingNotifService.init();
}

// root widget, shows a loading shell until init completes then hands off to approot
class NumerBootstrapApp extends StatelessWidget {
  final Future<void> initFuture;
  final ThemeMode initialTheme;
  final SharedPreferences prefs;
  final int appBuild;
  final CrashReporter crashReporter;
  const NumerBootstrapApp({
    super.key,
    required this.initFuture,
    required this.initialTheme,
    required this.prefs,
    required this.appBuild,
    required this.crashReporter,
  });

  bool get _isDark => switch (initialTheme) {
    ThemeMode.dark => true,
    ThemeMode.light => false,
    ThemeMode.system =>
      WidgetsBinding.instance.platformDispatcher.platformBrightness ==
          Brightness.dark,
  };

  void _keepAccent(Color accent) {
    final value = accent.toARGB32();
    if (prefs.getInt(_launchAccentKey) == value) return;
    unawaited(prefs.setInt(_launchAccentKey, value));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _isDark;
    final saved = prefs.getInt(_launchAccentKey);
    final accent = saved == null ? _defaultAccent : Color(saved);
    final theme = buildAppTheme(
      accent,
      isDark ? Brightness.dark : Brightness.light,
    );
    // one picture above both loaders, so nothing restarts between them
    return LaunchHost(
      splash: isDark ? _splashDark : _splashLight,
      accent: accent,
      scheme: theme.colorScheme,
      onAccent: _keepAccent,
      child: FutureBuilder<void>(
        future: initFuture,
        builder: (context, snapshot) =>
            snapshot.connectionState == ConnectionState.done
            ? _app()
            : _loader(theme),
      ),
    );
  }

  Widget _loader(ThemeData theme) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      // no navigator, it would look for a page named like the link that started the app
      builder: (context, _) => LoadingScreen(
        message:
            AppLocalizations.of(context)?.loadingProfile ??
            'Loading your profile',
        quiet: LaunchScope.stageOf(context).hidesPage,
      ),
    );
  }

  Widget _app() {
    return MultiProvider(
      providers: [
        Provider<CrashReporter>.value(value: crashReporter),
        ChangeNotifierProvider<AppConfigService>(
          create: (_) => AppConfigService(
            prefs: prefs,
            fetch: _fetchAppConfig,
            build: appBuild,
          ),
        ),
        ChangeNotifierProvider<SyncService>(
          create: (_) =>
              SyncService(appBuild: appBuild, crashReporter: crashReporter),
        ),
        Provider<PublicProfileSource>(
          create: (_) => FirestorePublicProfileSource(),
        ),
        Provider<GroupService>(
          create: (context) =>
              GroupService(profileSource: context.read<PublicProfileSource>()),
        ),
        Provider<GroupInvites>.value(value: const GroupInvites()),
        Provider<HabitService>(create: (_) => HabitService()),
        ChangeNotifierProvider<HomeLayoutStore>(
          create: (_) => HomeLayoutStore(prefs),
        ),
        ChangeNotifierProvider<UpcomingStore>(
          create: (_) => UpcomingStore(
            prefs,
            cancelNotification: (id) async {
              await Notifs.init();
              await Notifs.cancel(id);
            },
          ),
        ),
        ChangeNotifierProvider<ModuleShots>(create: (_) => ModuleShots()),
        Provider<TabCatalog>.value(value: tabCatalog),
        ChangeNotifierProvider<TabOrder>(create: (_) => TabOrder(prefs)),
        Provider<StreakDays>(create: (_) => StreakDays(prefs)),
        // it answers the first touch, nothing has to ask for it
        ChangeNotifierProvider<TouchFeedback>(
          lazy: false,
          create: (_) => TouchFeedback(prefs),
        ),
        ChangeNotifierProvider<AvatarMotion>(
          create: (_) => AvatarMotion(prefs),
        ),
        ChangeNotifierProvider<AppIcon>(create: (_) => AppIcon(prefs)),
        ChangeNotifierProvider<TelegramLinks>(
          create: (_) => TelegramLinks(prefs),
        ),
        ChangeNotifierProvider<MarketplaceContacts>(
          create: (_) => MarketplaceContacts(prefs),
        ),
        ChangeNotifierProxyProvider2<SyncService, HabitService, AppState>(
          create: (_) => AppState(),
          update: (_, syncService, habitService, appState) {
            final state = appState ?? AppState();
            state.bindSyncService(syncService);
            state.bindHabitService(habitService);
            habitService.startsOnMonday = () =>
                state.weekStart == WeekStart.monday;
            return state;
          },
        ),
        ChangeNotifierProvider<GradesStore>(
          create: (context) => GradesStore(prefs, context.read<AppState>()),
        ),
        ChangeNotifierProxyProvider<SyncService, AuthController>(
          create: (_) => AuthController(
            crashReporter: crashReporter,
            google: _useEmulator
                ? const EmulatorGoogleChooser('student@$universityDomain')
                : null,
          ),
          update: (_, syncService, authController) =>
              authController!..attachSyncService(syncService),
        ),
        Provider<NotificationPermission>(
          create: (_) => NotificationPermission(),
        ),
        Provider<ModuleSession>(
          create: (context) => ModuleSession(
            idToken: firebaseIdTokenProvider(FirebaseAuth.instance),
            currentUid: () => FirebaseAuth.instance.currentUser?.uid,
            signOut: () => signOutAndReset(context),
          ),
        ),
        ChangeNotifierProvider<CampusReminderSetting>(
          create: (context) => campusReminderSetting(context, prefs),
        ),
        ChangeNotifierProvider<MarketDeck>(
          create: (context) {
            final session = context.read<ModuleSession>();
            final config = context.read<AppConfigService>();
            return MarketDeck(
              prefs,
              isCurrent: session.isCurrent,
              connect: (uid) {
                final baseUrl = config.moduleBaseUrl('muto');
                return baseUrl == null
                    ? null
                    : MutoMarketSource(session, uid, baseUrl);
              },
            );
          },
        ),
        Provider<SyllabusReader>(
          create: (context) => SyllabusReader(
            address: () =>
                context.read<AppConfigService>().moduleBaseUrl(gpaFlag),
            session: context.read<ModuleSession>(),
          ),
        ),
      ],
      child: const AppRoot(),
    );
  }
}
