import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/account/widgets/settings/settings_notifications_section.dart';
import 'package:numer_app/l10n/app_localizations.dart';

class _FakeState extends ChangeNotifier implements AppState {
  final nudgeChanges = <bool>[];

  @override
  bool get sessionNotificationsEnabled => true;

  @override
  bool get allowNudges => nudgeChanges.lastOrNull ?? true;

  @override
  Future<void> setAllowNudges(bool value) async {
    nudgeChanges.add(value);
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<(_FakeState, CampusReminderSetting)> _pump(
  WidgetTester tester,
  String language,
) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final upcoming = UpcomingStore(prefs, cancelNotification: (_) async {});
  final campus = CampusReminderSetting(prefs, upcoming: upcoming);
  final state = _FakeState();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>.value(value: state),
        ChangeNotifierProvider<CampusReminderSetting>.value(value: campus),
      ],
      child: MaterialApp(
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: NumerTheme.build(
          seed: Colors.indigo,
          brightness: Brightness.light,
        ),
        home: const Scaffold(body: SettingsNotificationsSection(uid: 'u1')),
      ),
    ),
  );
  return (state, campus);
}

void main() {
  const labels = {
    'en': [
      'Notifications',
      'Study sessions',
      'Nudges from groups',
      'Campus reminders',
    ],
    'ru': [
      'Уведомления',
      'Учебные сессии',
      'Напоминания от групп',
      'Напоминания кампуса',
    ],
    'kk': [
      'Хабарландырулар',
      'Оқу сессиялары',
      'Топтардан еске салулар',
      'Кампус еске салулары',
    ],
  };
  for (final entry in labels.entries) {
    testWidgets('three notification rows render in ${entry.key}', (
      tester,
    ) async {
      await _pump(tester, entry.key);

      for (final label in entry.value) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.byType(NumerRow), findsNWidgets(3));
      expect(find.byType(Switch), findsNWidgets(3));
    });
  }

  testWidgets('tapping the nudge row disables group nudges', (tester) async {
    final (state, _) = await _pump(tester, 'en');

    await tester.tap(find.text('Nudges from groups'));
    await tester.pump();

    expect(state.nudgeChanges, [false]);
    expect(
      tester.widgetList<Switch>(find.byType(Switch)).elementAt(1).value,
      isFalse,
    );
  });

  testWidgets('tapping the campus row turns reminders off and on', (
    tester,
  ) async {
    final (_, campus) = await _pump(tester, 'en');
    final row = find.text('Campus reminders');

    await tester.tap(row);
    await tester.pumpAndSettle();

    expect(campus.isOn('u1'), isFalse);
    expect(tester.widgetList<Switch>(find.byType(Switch)).last.value, isFalse);

    await tester.tap(row);
    await tester.pumpAndSettle();

    expect(campus.isOn('u1'), isTrue);
    expect(tester.widgetList<Switch>(find.byType(Switch)).last.value, isTrue);
  });
}
