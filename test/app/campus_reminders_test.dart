import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/app/campus_reminders.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _channel = MethodChannel('dexterous.com/flutter/local_notifications');

void main() {
  testWidgets('switching campus reminders off and on schedules them again', (
    tester,
  ) async {
    await initializeDateFormatting('en');
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    final scheduled = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_channel, (
      call,
    ) async {
      if (call.method == 'zonedSchedule') {
        scheduled.add((call.arguments as Map)['title']);
      }
      return call.method == 'initialize' ? true : null;
    });
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = UpcomingStore(prefs, cancelNotification: (_) async {});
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
    late CampusReminderSetting setting;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<UpcomingStore>.value(value: store),
          ChangeNotifierProvider<AppState>(create: (_) => AppState()),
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

    await tester.runAsync(() async {
      await setting.set('u1', false);
      expect(scheduled, isEmpty);
      await setting.set('u1', true);
    });

    expect(scheduled, isNotEmpty);
    expect(scheduled.toSet(), {'Concert'});
  });
}
