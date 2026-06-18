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

import 'package:numer_app/l10n/app_localizations.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/app/app_theme.dart';
import 'package:numer_app/app/numer_app.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/data/local_database.dart';
import 'package:numer_app/core/data/storage.dart';
import 'package:numer_app/core/data/sync_service.dart';
import 'package:numer_app/core/firebase_options.dart';
import 'package:numer_app/core/identity/id_token_provider.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/core/notifications/notification_permission.dart';
import 'package:numer_app/core/notifications/notifications.dart';
import 'package:numer_app/core/notifications/push_taps.dart';
import 'package:numer_app/core/notifications/recording_notification_service.dart';
import 'package:numer_app/core/observability/crash_reporter.dart';
import 'package:numer_app/core/startup_metrics.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/features/home/home.dart';
import 'package:numer_app/features/news/news.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:numer_app/shared/widgets/loading_screen.dart';

// activates firebase app check, skipped on web, emulator and non-release builds
Future<void> _activateAppCheck({required bool useEmulator}) async {
  if (useEmulator) return;
  if (kIsWeb) {
    return;
  }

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

// the framework handler that was already installed still runs
void installCrashHooks(CrashReporter reporter) {
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    reporter.recordError(
      details.exception,
      details.stack ?? StackTrace.empty,
      fatal: true,
    );
    previous?.call(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    reporter.recordError(error, stack, fatal: true);
    return true;
  };
}

// crash reporting is optional, so its failure must not stop the rest of startup
Future<void> startCrashReporting(
  CrashReporter reporter, {
  required bool installHooks,
}) async {
  try {
    await reporter.init();
  } on FirebaseException catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(exception: error, stack: stack),
    );
    return;
  }
  if (installHooks) installCrashHooks(reporter);
}

// app entrypoint, preloads the stored theme then mounts the bootstrap widget
Future<void> startApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  StartupMetrics.markAppStart();

  // Preload stored theme to avoid initial flicker to system theme.
  // This MUST happen before runApp() so the first frame uses the correct theme.
  final (prefs, packageInfo) = await (
    SharedPreferences.getInstance(),
    PackageInfo.fromPlatform(),
  ).wait;
  final storedTheme = prefs.getString(AppState.kThemePrefsKey);
  final initialTheme = _parseThemeMode(storedTheme);
  AppState.setInitialThemeMode(initialTheme);

  const useEmulator = bool.fromEnvironment(
    'USE_FIRESTORE_EMULATOR',
    defaultValue: false,
  );
  if (useEmulator && kReleaseMode && appEnv == 'production') {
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
    useEmulator: useEmulator,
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

Future<Map<String, dynamic>?> _fetchFeed() async {
  final snapshot = await FirebaseFirestore.instance
      .doc('feed/current')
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

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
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
                create: (_) => SyncService(
                  appBuild: appBuild,
                  crashReporter: crashReporter,
                ),
              ),
              Provider<PublicProfileSource>(
                create: (_) => FirestorePublicProfileSource(),
              ),
              Provider<GroupService>(
                create: (context) => GroupService(
                  profileSource: context.read<PublicProfileSource>(),
                ),
              ),
              Provider<HabitService>(create: (_) => HabitService()),
              ChangeNotifierProvider<LastCourseStore>(
                create: (_) => LastCourseStore(prefs),
              ),
              ChangeNotifierProvider<HomeLayoutStore>(
                create: (_) => HomeLayoutStore(prefs),
              ),
              ChangeNotifierProvider<NewsReadStore>(
                create: (_) => NewsReadStore(prefs),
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
              ChangeNotifierProvider<CampusReminderSetting>(
                create: (context) => CampusReminderSetting(
                  prefs,
                  upcoming: context.read<UpcomingStore>(),
                ),
              ),
              ChangeNotifierProvider<FeedRepository>(
                create: (_) => FeedRepository(prefs: prefs, fetch: _fetchFeed),
              ),
              ChangeNotifierProxyProvider2<SyncService, HabitService, AppState>(
                create: (_) => AppState(),
                update: (_, syncService, habitService, appState) {
                  final state = appState ?? AppState();
                  state.bindSyncService(syncService);
                  state.bindHabitService(habitService);
                  return state;
                },
              ),
              ChangeNotifierProvider<GradesStore>(
                create: (context) =>
                    GradesStore(prefs, context.read<AppState>()),
              ),
              ChangeNotifierProxyProvider<SyncService, AuthController>(
                create: (_) => AuthController(crashReporter: crashReporter),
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
            ],
            child: const AppRoot(),
          );
        }

        // Use the preloaded theme for the loading screen to avoid flicker.
        // Use exact native splash colors for seamless transition.
        final systemBrightness =
            WidgetsBinding.instance.platformDispatcher.platformBrightness;
        final isDark =
            initialTheme == ThemeMode.dark ||
            (initialTheme == ThemeMode.system &&
                systemBrightness == Brightness.dark);
        // Match native splash colors exactly: #FFFFFF (light) / #121212 (dark)
        final bgColor = isDark
            ? const Color(0xFF121212)
            : const Color(0xFFFFFFFF);
        final fgColor = isDark ? Colors.white70 : Colors.black87;

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: lightFallbackTheme,
          darkTheme: darkFallbackTheme,
          themeMode: initialTheme,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              final message =
                  AppLocalizations.of(context)?.loadingProfile ??
                  'Loading your profile';
              return LoadingScreen(
                message: message,
                backgroundColor: bgColor,
                foregroundColor: fgColor,
              );
            },
          ),
        );
      },
    );
  }
}
