import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/app_icon/app_icon.dart';
import 'package:numer_app/core/feedback/touch_feedback.dart';
import 'package:numer_app/core/config/app_config.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/navigation/tab_order.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/core/notifications/notification_permission.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/events/events.dart';
import 'package:numer_app/features/muto/muto.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const settingsRows = {
  'en': [
    ...['Appearance', 'Language', 'Week starts on', 'Progress bar'],
    ...['Notifications', 'Export to calendar'],
  ],
  'ru': [
    ...['Внешний вид', 'Язык', 'Начало недели', 'Полоса прогресса'],
    ...['Уведомления', 'Экспорт в календарь'],
  ],
  'kk': [
    ...['Сыртқы түрі', 'Тіл', 'Апта басталуы', 'Прогресс жолағы'],
    ...['Хабарландырулар', 'Күнтізбеге экспорттау'],
  ],
};

class _FakeUser implements User {
  @override
  String get uid => 'u1';

  @override
  String? get displayName => 'Aru';

  @override
  String? get email => 'student@example.test';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class SettingsAuth extends ChangeNotifier implements AuthController {
  final names = <String>[];
  final passwords = <String?>[];

  @override
  bool deletesWithPassword = true;
  DeleteAccountFailure? failure;

  // held open while a test looks at the loading state
  Future<void>? answer;

  @override
  final User? currentUser = _FakeUser();

  @override
  Future<void> updateDisplayName(String name) async => names.add(name);

  @override
  Future<DeleteAccountFailure?> deleteAccount({
    String? password,
    Future<void> Function()? beforeDelete,
  }) async {
    passwords.add(password);
    await answer;
    if (failure == null) await beforeDelete?.call();
    return failure;
  }

  @override
  Map<String, dynamic>? get profile => null;

  @override
  bool get isProfileReady => true;

  @override
  bool get isBusy => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class SettingsState extends ChangeNotifier implements AppState {
  final views = <ProgressView>[];
  final accents = <Color>[];
  final saved = <Map<String, Object?>>[];
  int stops = 0;

  @override
  int get streakCount => 0;

  @override
  List<Course> get courses => [];
  @override
  List<({String name, int colorValue})> get userColorPresets => [
    (name: 'Sea', colorValue: 0xFF006994),
  ];
  @override
  Future<void> setAccentColor(Color color) async {
    accents.add(color);
    notifyListeners();
  }

  @override
  Future<void> stopAndSaveAllActiveSessions() async => stops++;

  @override
  Future<void> saveProfile({
    required String name,
    String? goal,
    String? majorText,
    String? contact,
    int? avatarIndex,
    int? avatarColorValue,
  }) async => saved.add({
    'name': name,
    'goal': goal,
    'major': majorText,
    'contact': contact,
    'avatar': avatarIndex,
    'color': avatarColorValue,
  });

  bool _nudges = true;
  @override
  Future<void> setAllowNudges(bool value) async {
    _nudges = value;
    notifyListeners();
  }

  @override
  Future<void> setSessionNotificationsEnabled(bool value) async {
    _sessions = value;
    notifyListeners();
  }

  bool _sessions = true;

  @override
  bool get isLoaded => true;
  @override
  ThemeMode get themeMode => ThemeMode.light;
  @override
  Color get accentColor => accents.lastOrNull ?? const Color(0xFF448AFF);
  @override
  WeekStart get weekStart => WeekStart.monday;
  @override
  ProgressView get progressView => views.lastOrNull ?? ProgressView.week;
  @override
  bool get eisenhowerMatrixEnabled => false;
  @override
  bool get sessionNotificationsEnabled => _sessions;
  @override
  bool get allowNudges => _nudges;
  @override
  String? get profileName => 'Aru Bek';
  @override
  String? get major => 'Biology';
  @override
  String? get profileContact => null;
  @override
  String? get profileGoal => null;
  @override
  int? get profileAvatarIndex => 0;
  @override
  int? get profileAvatarColorValue => null;
  @override
  Null get profileAvatarImage => null;

  final locales = <Locale?>[];

  @override
  Locale? get locale => locales.lastOrNull;

  @override
  Future<void> setLocale(Locale? value) async {
    locales.add(value);
    notifyListeners();
  }

  @override
  Future<void> setProgressView(ProgressView value) async {
    views.add(value);
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class SettingsSync extends ChangeNotifier implements SyncService {
  SettingsSync([this.status = SyncStatus.upToDate]);

  int pushes = 0;

  @override
  final SyncStatus status;

  @override
  bool get hasParkedRecords => false;

  @override
  Future<void> syncNow({
    bool force = false,
    bool full = false,
    bool startup = false,
  }) async {}

  @override
  Future<void> pushNow() async => pushes++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final fiveTabs = [
  for (final label in ['Home', 'Habits', 'Study', 'Groups', 'Campus'])
    TabChoice(
      id: label.toLowerCase(),
      label: label,
      icon: Icons.circle_outlined,
      selectedIcon: Icons.circle,
    ),
];

Future<SettingsState> pumpSettings(
  WidgetTester tester,
  Widget home, {
  String language = 'en',
  Size size = const Size(390, 844),
  double textScale = 1,
  EdgeInsets padding = EdgeInsets.zero,
  SettingsAuth? auth,
  SettingsSync? sync,
  bool settles = true,
  Uri? marketplace,
  Uri? events,
  ModuleSession? session,
  NotificationPermission? permission,
  Map<String, Object> stored = const {},
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({...stored});
  final prefs = await SharedPreferences.getInstance();
  final upcoming = UpcomingStore(prefs, cancelNotification: (_) async {});
  final state = SettingsState();
  await prefs.setString(
    'app_config_v1',
    AppConfig(
      minSupportedBuild: 0,
      modules: {
        for (final (id, url) in [('muto', marketplace), ('events', events)])
          if (url != null)
            id: ModuleFlag(
              enabled: true,
              rollout: 100,
              allow: const [],
              minBuild: 0,
              baseUrl: url,
            ),
      },
    ).toJson(),
  );
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>.value(value: state),
        ChangeNotifierProvider<AuthController>(
          create: (_) => auth ?? SettingsAuth(),
        ),
        ChangeNotifierProvider<SyncService>(
          create: (_) => sync ?? SettingsSync(),
        ),
        if (permission != null)
          Provider<NotificationPermission>.value(value: permission),
        Provider<TabCatalog>.value(value: TabCatalog((_) => fiveTabs)),
        ChangeNotifierProvider<TabOrder>(create: (_) => TabOrder(prefs)),
        ChangeNotifierProvider<UpcomingStore>.value(value: upcoming),
        ChangeNotifierProvider<AppConfigService>(
          create: (_) =>
              AppConfigService(prefs: prefs, fetch: () async => null, build: 1),
        ),
        Provider<ModuleSession>.value(
          value:
              session ??
              ModuleSession(
                idToken: ({bool forceRefresh = false}) async => 'token',
                currentUid: () => 'u1',
                signOut: () async {},
              ),
        ),
        ChangeNotifierProvider<TelegramLinks>(
          create: (_) => TelegramLinks(prefs),
        ),
        ChangeNotifierProvider<MarketplaceContacts>(
          create: (_) => MarketplaceContacts(prefs),
        ),
        ChangeNotifierProvider<TouchFeedback>(
          create: (_) => TouchFeedback(prefs),
        ),
        ChangeNotifierProvider<AppIcon>(create: (_) => AppIcon(prefs)),
        ChangeNotifierProvider<AvatarMotion>(
          create: (_) => AvatarMotion(prefs),
        ),
        ChangeNotifierProvider<CampusReminderSetting>(
          create: (_) => CampusReminderSetting(prefs, upcoming: upcoming),
        ),
      ],
      child: MaterialApp(
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: NumerTheme.build(
          seed: Colors.indigo,
          brightness: Brightness.light,
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            padding: padding,
          ),
          child: child!,
        ),
        home: home,
      ),
    ),
  );
  if (settles) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
  return state;
}
