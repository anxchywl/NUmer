import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/app/campus_reminders.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/core/observability/crash_reporter.dart';
import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _channel = MethodChannel('dexterous.com/flutter/local_notifications');

void main() {
  late List<(String, String)> scheduled;
  late UpcomingStore store;

  Future<CampusReminderSetting> pumpSetting(WidgetTester tester) async {
    for (final language in ['en', 'ru']) {
      await initializeDateFormatting(language);
    }
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    scheduled = [];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_channel, (
      call,
    ) async {
      if (call.method == 'zonedSchedule') {
        final arguments = call.arguments as Map;
        scheduled.add((arguments['title'], arguments['body']));
      }
      return call.method == 'initialize' ? true : null;
    });
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    store = UpcomingStore(prefs, cancelNotification: (_) async {});
    late CampusReminderSetting setting;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<UpcomingStore>.value(value: store),
          ChangeNotifierProvider<AppState>(create: (_) => AppState()),
          Provider<CrashReporter>(create: (_) => NoopCrashReporter()),
          Provider<ModuleSession>(
            create: (_) => ModuleSession(
              idToken: ({bool forceRefresh = false}) async => '',
              currentUid: () => 'u1',
              signOut: () async {},
            ),
          ),
          ChangeNotifierProvider<CampusReminderSetting>(
            create: (context) => campusReminderSetting(context, prefs),
          ),
        ],
        child: Builder(
          builder: (context) {
            setting = context.read<CampusReminderSetting>();
            return const SizedBox();
          },
        ),
      ),
    );
    return setting;
  }

  testWidgets('switching campus reminders off and on schedules them again', (
    tester,
  ) async {
    final setting = await pumpSetting(tester);
    await tester.runAsync(() async {
      await store.put(
        'u1',
        UpcomingItem(
          id: 'events:41',
          moduleId: 'events',
          kind: UpcomingKind.eventReminder,
          title: 'Concert',
          startsAt: DateTime.now().add(const Duration(days: 3)),
          route: '/module/events',
          moduleItem: 'token-1',
        ),
      );
      await setting.set('u1', false);
      expect(scheduled, isEmpty);
      await setting.set('u1', true);
    });

    expect(scheduled, isNotEmpty);
    expect(scheduled.map((it) => it.$1).toSet(), {'Concert'});
  });

  testWidgets('a new language plans piano reminders and the bell again', (
    tester,
  ) async {
    final setting = await pumpSetting(tester);
    await tester.runAsync(() async {
      await store.put(
        'u1',
        UpcomingItem(
          id: 'clavis:b1',
          moduleId: 'clavis',
          kind: UpcomingKind.pianoBooking,
          title: 'Piano room',
          startsAt: DateTime.now().add(const Duration(days: 3)),
          route: '/module/clavis',
        ),
      );
      await setting.setPianoOpening('u1', true);
      await setting.speak('u1', 'ru');
    });

    final l10n = lookupAppLocalizations(const Locale('ru'));
    expect(store.upcoming('u1').single.title, l10n.moduleClavisTitle);
    expect(scheduled, hasLength(3));
    expect(scheduled.map((it) => it.$1).toSet(), {l10n.moduleClavisTitle});
    expect(scheduled.last.$2, l10n.clavisOpeningBody);
  });
}
