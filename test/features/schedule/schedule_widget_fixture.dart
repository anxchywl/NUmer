import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/schedule/schedule.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';

import 'schedule_fixture.dart';

// monday 18 january 2027, 09:20 on campus
final _monday = DateTime.utc(2027, 1, 18, 4, 20);

Future<FakePlans> openSchedule(
  WidgetTester tester, {
  List<ClassPick> picks = const [],
  DateTime? now,
  ClassTimetable? shown,
  Locale locale = const Locale('en'),
  double scale = 1,
  Size size = const Size(390, 844),
  bool isTab = false,
  bool reduceMotion = false,
  bool settle = true,
  FakePlans? stored,
  ClassTimetableSource? source,
  Brightness brightness = Brightness.light,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final plans = stored ?? FakePlans(picks);
  final screen = ScheduleScreen(
    source: source ?? FakeTimetable(shown ?? timetable()),
    openPlans: () => plans,
    now: () => now ?? _monday,
  );
  await tester.pumpWidget(
    MaterialApp(
      theme: NumerTheme.build(seed: Colors.indigo, brightness: brightness),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: reduceMotion,
        ),
        child: child!,
      ),
      home: isTab
          ? NumerTabScope(
              trailing: const SizedBox.square(dimension: 48),
              child: screen,
            )
          : screen,
    ),
  );
  if (settle) await tester.pumpAndSettle();
  return plans;
}
