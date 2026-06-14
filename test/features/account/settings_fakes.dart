import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/sync_service.dart';
import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  @override
  final User? currentUser = _FakeUser();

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
  final ranges = <HomeSummaryRange>[];
  final views = <ProgressView>[];
  final notes = <bool>[];

  @override
  bool get isLoaded => true;
  @override
  ThemeMode get themeMode => ThemeMode.light;
  @override
  Color get accentColor => Colors.indigo;
  @override
  WeekStart get weekStart => WeekStart.monday;
  @override
  HomeSummaryRange get homeSummaryRange =>
      ranges.lastOrNull ?? HomeSummaryRange.today;
  @override
  ProgressView get progressView => views.lastOrNull ?? ProgressView.week;
  @override
  bool get quickNotesEnabled => notes.lastOrNull ?? true;
  @override
  bool get eisenhowerMatrixEnabled => false;
  @override
  bool get sessionNotificationsEnabled => true;
  @override
  bool get allowNudges => true;
  @override
  String? get profileName => 'Aru Bek';
  @override
  String? get major => null;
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

  @override
  Future<void> setHomeSummaryRange(HomeSummaryRange value) async {
    ranges.add(value);
    notifyListeners();
  }

  @override
  Future<void> setProgressView(ProgressView value) async {
    views.add(value);
    notifyListeners();
  }

  @override
  Future<void> setQuickNotesEnabled(bool value) async {
    notes.add(value);
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSync extends ChangeNotifier implements SyncService {
  @override
  SyncStatus get status => SyncStatus.upToDate;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<SettingsState> pumpSettings(
  WidgetTester tester,
  Widget home, {
  String language = 'en',
  Size size = const Size(390, 844),
  double textScale = 1,
  EdgeInsets padding = EdgeInsets.zero,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final upcoming = UpcomingStore(prefs, cancelNotification: (_) async {});
  final state = SettingsState();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>.value(value: state),
        ChangeNotifierProvider<AuthController>(create: (_) => SettingsAuth()),
        ChangeNotifierProvider<SyncService>(create: (_) => _FakeSync()),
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
  await tester.pumpAndSettle();
  return state;
}
