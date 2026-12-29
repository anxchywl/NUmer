import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/app/shell/app_shell.dart';
import 'package:numer_app/app/shell/shell_tabs.dart';
import 'package:numer_app/core/navigation/tab_order.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/core/notifications/notification_permission.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/courses/course.dart';
import 'package:numer_app/features/events/events.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/features/home/home.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/home/home_fakes.dart' show habit;
import '../../features/gradus/grades_screen_fakes.dart';

class _FakeUser implements User {
  @override
  String get uid => 'u1';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuth extends ChangeNotifier implements AuthController {
  @override
  User? get currentUser => _FakeUser();

  @override
  bool get isProfileReady => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// an empty signed in state with nothing running
class FakeShellState extends ChangeNotifier implements AppState {
  @override
  Color get accentColor => const Color(0xFF448AFF);

  @override
  List<Course> get courses => const [];

  @override
  String? get profileName => null;

  @override
  int? get profileAvatarIndex => null;

  @override
  int? get profileAvatarColorValue => null;

  @override
  Uint8List? get profileAvatarImage => null;

  @override
  int get streakCount => 0;

  @override
  bool get eisenhowerMatrixEnabled => false;

  @override
  bool get requiresProfileSetup => true;

  @override
  String? get activeSessionKind => null;

  @override
  String? get activeSessionCourseId => null;

  @override
  Map<String, bool> get timerRunning => const {};

  @override
  Map<String, bool> get stopwatchRunning => const {};

  @override
  Map<String, bool> get pomodoroRunning => const {};

  @override
  bool get hasAnyActiveSession => false;

  @override
  ProgressView get progressView => ProgressView.off;

  @override
  WeekStart get weekStart => WeekStart.monday;

  @override
  bool get isHydrated => true;

  @override
  int todayTotalSeconds() => 0;

  @override
  Future<List<Map<String, int>>> dailySeries(DateTime start, int days) async =>
      List.generate(days, (_) => const {});

  @override
  Future<Map<String, int>> secondsByCourseBetween(
    DateTime startLocal,
    DateTime endLocal,
  ) async => const {};

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSync extends ChangeNotifier implements SyncService {
  @override
  SyncStatus get status => SyncStatus.upToDate;

  @override
  String? get lastError => null;

  @override
  bool get hasParkedRecords => false;

  @override
  Future<void> pushNow() async {}

  @override
  void addAfterPullListener(Future<void> Function() listener) {}

  @override
  void removeAfterPullListener(Future<void> Function() listener) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHabits implements HabitService {
  @override
  Stream<List<Habit>> habitsStream(String userId) =>
      Stream.value([habit('read')]);

  @override
  Stream<List<Habit>> archivedHabitsStream(String userId) =>
      Stream.value(const []);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// the shrinking page view lands on groups for a frame before jumping home
class _FakeGroups implements GroupService {
  @override
  Stream<List<GroupMembership>?> watchKnownMemberships(String uid) =>
      const Stream.empty();

  @override
  Stream<List<Group>> watchPublicGroups() => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// everything the shell reads besides the config, the account and its state
List<SingleChildWidget> shellProviders(SharedPreferences prefs) => [
  ChangeNotifierProvider<SyncService>(create: (_) => _FakeSync()),
  Provider<GroupService>(create: (_) => _FakeGroups()),
  ChangeNotifierProvider<GradesStore>(create: (_) => noGrades()),
  Provider<HabitService>(create: (_) => _FakeHabits()),
  Provider<ModuleSession>(
    create: (_) => ModuleSession(
      idToken: ({bool forceRefresh = false}) async =>
          throw StateError('no module account'),
      currentUid: () => null,
      signOut: () async {},
    ),
  ),
  ChangeNotifierProvider<HomeLayoutStore>(
    create: (_) => HomeLayoutStore(prefs),
  ),
  Provider<TabCatalog>.value(value: tabCatalog),
  ChangeNotifierProvider<TabOrder>(create: (_) => TabOrder(prefs)),
  ChangeNotifierProvider<UpcomingStore>(
    create: (_) => UpcomingStore(prefs, cancelNotification: (_) async {}),
  ),
];

Future<void> pumpShell(
  WidgetTester tester,
  AppConfigService config, {
  List<ModuleDescriptor> registry = const [],
  AppState? state,
  ModuleSession? session,
  NotificationPermission? permission,
  CampusReminderSetting? campus,
  GroupInvites invites = const GroupInvites(),
  void Function(BuildContext context, Course course)? openCourse,
}) async {
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppConfigService>.value(value: config),
        ChangeNotifierProvider<AuthController>(create: (_) => _FakeAuth()),
        ChangeNotifierProvider<AppState>.value(
          value: state ?? FakeShellState(),
        ),
        Provider<GroupInvites>.value(value: invites),
        ...shellProviders(prefs),
        if (session != null) Provider<ModuleSession>.value(value: session),
        ChangeNotifierProvider<TelegramLinks>(
          create: (_) => TelegramLinks(prefs),
        ),
        if (campus != null)
          ChangeNotifierProvider<CampusReminderSetting>.value(value: campus),
        if (permission != null)
          Provider<NotificationPermission>.value(value: permission),
      ],
      child: MaterialApp(
        theme: NumerTheme.build(
          seed: Colors.indigo,
          brightness: Brightness.light,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AppShell(registry: registry, openCourse: openCourse ?? (_, _) {}),
      ),
    ),
  );
}
