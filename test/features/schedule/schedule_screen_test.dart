import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/schedule/data/class_plan.dart';
import 'package:numer_app/features/schedule/data/class_timetable.dart';
import 'package:numer_app/features/schedule/schedule_screen.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';

import 'schedule_fixture.dart';

// monday 18 january 2027, 09:20 on campus
final _monday = DateTime.utc(2027, 1, 18, 4, 20);

Future<FakePlans> open(
  WidgetTester tester, {
  List<ClassPick> picks = const [],
  DateTime? now,
  ClassTimetable? shown,
  Locale locale = const Locale('en'),
  double scale = 1,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final plans = FakePlans(picks);
  await tester.pumpWidget(
    MaterialApp(
      theme: NumerTheme.build(
        seed: Colors.indigo,
        brightness: Brightness.light,
      ),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: ScheduleScreen(
        source: FakeTimetable(shown ?? timetable()),
        openPlans: () => plans,
        now: () => now ?? _monday,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return plans;
}

const _both = [physicsPick, algebraPick];

void main() {
  testWidgets('today is a list with what is left of the class that is on', (
    tester,
  ) async {
    await open(tester, picks: _both);
    expect(find.text('PHYS 161'), findsOneWidget);
    expect(find.text('MATH 161'), findsOneWidget);
    expect(find.text('30 min left'), findsOneWidget);
  });

  testWidgets('a swipe turns the day and an empty one says so', (tester) async {
    await open(tester, picks: _both);
    await tester.fling(find.text('PHYS 161'), const Offset(-200, 0), 800);
    await tester.pumpAndSettle();
    expect(find.text('Lab'), findsOneWidget);
    await tester.tap(find.text('22'));
    await tester.pumpAndSettle();
    expect(find.text('No classes'), findsOneWidget);
  });

  testWidgets('the week shows every class and leads to its day', (
    tester,
  ) async {
    await open(tester, picks: _both);
    await tester.tap(find.byTooltip('Whole week'));
    await tester.pumpAndSettle();
    expect(find.text('PHYS 161'), findsNWidgets(3));
    expect(find.text('MATH 161'), findsNWidgets(2));
    await tester.tap(find.text('19').first);
    await tester.pumpAndSettle();
    expect(find.text('Lab'), findsOneWidget);
    expect(find.byTooltip('Whole week'), findsOneWidget);
  });

  testWidgets('before the term it opens on the first day', (tester) async {
    await open(tester, picks: _both, now: DateTime.utc(2026, 12, 28));
    expect(find.text('PHYS 161'), findsOneWidget);
    expect(find.text('11'), findsOneWidget);
  });

  testWidgets('a break and the exams have no classes', (tester) async {
    await open(tester, picks: _both, now: DateTime.utc(2027, 3, 1, 6));
    expect(find.text('No classes'), findsOneWidget);
    await open(tester, picks: _both, now: DateTime.utc(2027, 4, 27, 6));
    await tester.pumpWidget(const SizedBox());
    await open(tester, picks: _both, now: DateTime.utc(2027, 4, 27, 6));
    expect(find.text('Exams'), findsOneWidget);
  });

  testWidgets('after the exams there is no timetable', (tester) async {
    await open(tester, picks: _both, now: DateTime.utc(2027, 7));
    expect(find.text('No timetable yet'), findsOneWidget);
  });

  testWidgets('a class opens with what the course asks for', (tester) async {
    await open(tester, picks: _both);
    await tester.tap(find.text('PHYS 161'));
    await tester.pumpAndSettle();
    expect(find.text('MATH 161 Calculus I (C and above)'), findsOneWidget);
    expect(find.text('SoE'), findsOneWidget);
    await tester.tap(find.byTooltip('Change the time'));
    await tester.pumpAndSettle();
    expect(find.text('Build'), findsOneWidget);
    expect(find.text('Mon, Wed 09:00'), findsOneWidget);
  });

  testWidgets('a section gone from the timetable is named', (tester) async {
    await open(
      tester,
      picks: const [
        physicsPick,
        ClassPick(code: 'MATH 161', color: 1, sections: {'L': '9L'}),
      ],
    );
    expect(find.text('Choose again: MATH 161'), findsOneWidget);
  });

  testWidgets('a course gone from the timetable is removed by hand', (
    tester,
  ) async {
    final plans = await open(
      tester,
      picks: _both,
      shown: timetable([
        term([algebra]),
      ]),
    );
    expect(find.text('Choose again: PHYS 161'), findsOneWidget);
    await tester.tap(find.byTooltip('Build'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Courses'));
    await tester.pumpAndSettle();
    expect(find.text('Not in the timetable any more'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove the course'));
    await tester.pumpAndSettle();
    expect(find.text('Not in the timetable any more'), findsNothing);
    await tester.tapAt(const Offset(195, 20));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();
    expect(plans.picksOf('826'), [algebraPick]);
  });

  testWidgets('an old timetable says its day', (tester) async {
    await open(tester, picks: _both);
    expect(find.textContaining('The timetable is from'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await open(tester, picks: _both, now: DateTime.utc(2026, 12, 28));
    expect(find.textContaining('The timetable is from'), findsNothing);
  });

  testWidgets('from nothing to a saved week', (tester) async {
    final plans = await open(tester);
    expect(find.text('Nothing yet'), findsOneWidget);
    await tester.tap(find.byTooltip('Build'));
    await tester.pumpAndSettle();
    for (final (query, code) in [('phys', 'PHYS 161'), ('math', 'MATH 161')]) {
      await tester.enterText(find.byType(TextField), query);
      await tester.pumpAndSettle();
      await tester.tap(find.text(code));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Add'));
      await tester.pumpAndSettle();
    }
    await tester.tapAt(const Offset(195, 20));
    await tester.pumpAndSettle();
    expect(find.text('1 of 3'), findsOneWidget);
    await tester.tap(find.byTooltip('Next week'));
    await tester.pumpAndSettle();
    expect(find.text('2 of 3'), findsOneWidget);
    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();
    expect(plans.picksOf('826'), hasLength(2));
    expect(find.text('Build'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a tapped class shows its other times and moves there', (
    tester,
  ) async {
    final plans = await open(tester, picks: const [physicsPick]);
    await tester.tap(find.byTooltip('Build'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lab'));
    await tester.pumpAndSettle();
    expect(find.text('Tue 10:00'), findsOneWidget);
    await tester.tap(find.text('15:00'));
    await tester.pumpAndSettle();
    expect(find.text('Thu 15:00'), findsOneWidget);
    expect(find.byTooltip('Let it move'), findsOneWidget);
    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();
    expect(plans.picksOf('826').single.sections['Lb'], '3Lb');
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('fits a small phone with large text, ${locale.languageCode}', (
      tester,
    ) async {
      await open(
        tester,
        picks: _both,
        locale: locale,
        scale: 1.6,
        size: const Size(320, 568),
      );
      final l10n = await AppLocalizations.delegate.load(locale);
      await tester.tap(find.byTooltip(l10n.scheduleWeek));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(l10n.buildTitle));
      await tester.pumpAndSettle();
      await tester.tap(find.text('PHYS 161').first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
