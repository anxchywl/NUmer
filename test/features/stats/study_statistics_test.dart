import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/features/stats/stats.dart';
import 'package:numer_app/shared/widgets/bar_row.dart';

import '../../time_zones/session_storage.dart';
import '../study/study_fakes.dart';

final _now = DateTime(2026, 6, 17, 14);

class _State extends StudyState {
  _State(WeekStart start)
    : super(
        courses: [
          studyCourse('a', name: 'Algebra'),
          studyCourse('b', name: 'Biology'),
        ],
      ) {
    weekStart = start;
  }
}

Future<void> _pump(
  WidgetTester tester, {
  WeekStart weekStart = WeekStart.monday,
  List<String>? opened,
  String language = 'en',
  Brightness brightness = Brightness.light,
  double textScale = 1,
  Size size = const Size(390, 1600),
}) => pumpStudy(
  tester,
  _State(weekStart),
  Scaffold(
    body: SingleChildScrollView(
      child: StudyStatistics(
        clock: () => _now,
        onOpenCourse: (_, course) => opened?.add(course.id),
      ),
    ),
  ),
  language: language,
  brightness: brightness,
  textScale: textScale,
  size: size,
);

int _bars(WidgetTester tester) =>
    tester.widget<BarRow>(find.byType(BarRow)).values.length;

void main() {
  useSessionStorage();

  testWidgets('neither habits nor a calendar are part of it', (tester) async {
    await addStudy(tester, 'a', DateTime(2026, 6, 15, 10));
    await _pump(tester);

    expect(
      find.textContaining(RegExp('habit', caseSensitive: false)),
      findsNothing,
    );
    expect(find.text('Study days'), findsNothing);
  });

  testWidgets('the week starts on the day the app is set to', (tester) async {
    await addStudy(tester, 'a', DateTime(2026, 6, 14, 10));
    await _pump(tester, weekStart: WeekStart.sunday);

    expect(find.text('Algebra'), findsOneWidget);
  });

  testWidgets('courses are listed by their time and open', (tester) async {
    await addStudy(tester, 'a', DateTime(2026, 6, 15, 10), minutes: 30);
    await addStudy(tester, 'b', DateTime(2026, 6, 16, 10), minutes: 90);
    final opened = <String>[];
    await _pump(tester, opened: opened);

    expect(
      tester.getTopLeft(find.text('Biology')).dy,
      lessThan(tester.getTopLeft(find.text('Algebra')).dy),
    );
    await tester.tap(find.text('Algebra'));
    expect(opened, ['a']);
  });

  testWidgets('time of a missing course is counted and listed', (tester) async {
    await addStudy(tester, 'a', DateTime(2026, 6, 15, 10), minutes: 30);
    await addStudy(tester, 'gone', DateTime(2026, 6, 16, 10), minutes: 90);
    final opened = <String>[];
    await _pump(tester, opened: opened);

    expect(tester.widget<BarRow>(find.byType(BarRow)).values, [
      1800, 5400, 0, 0, 0, 0, 0, //
    ]);
    expect(find.text('1 h 30 min'), findsOneWidget);
    await tester.tap(find.text('Course'));
    expect(opened, isEmpty);
  });

  testWidgets('the periods change and go back and forward', (tester) async {
    await addStudy(tester, 'a', DateTime(2026, 6, 9, 10));
    await _pump(tester);
    expect(find.text('15 - 21 Jun'), findsOneWidget);

    await tester.tap(find.byTooltip('Next week'), warnIfMissed: false);
    await tester.tap(find.byTooltip('Previous week'));
    await tester.pumpAndSettle();
    expect(find.text('8 - 14 Jun'), findsOneWidget);
    expect(find.text('Algebra'), findsOneWidget);

    await tester.tap(find.byTooltip('Next week'));
    await tester.pumpAndSettle();
    expect(find.text('15 - 21 Jun'), findsOneWidget);

    await tester.tap(find.text('Month'));
    await tester.pumpAndSettle();
    expect(_bars(tester), 30);
  });

  testWidgets('a tapped column shows its courses, again the period', (
    tester,
  ) async {
    await addStudy(tester, 'a', DateTime(2026, 6, 15, 10), minutes: 30);
    await addStudy(tester, 'b', DateTime(2026, 6, 16, 10), minutes: 90);
    await _pump(tester);
    final height = tester.getSize(find.byType(StudyStatistics)).height;

    await tester.tap(find.bySemanticsLabel('Monday 15 Jun, 30 min'));
    await tester.pumpAndSettle();
    expect(find.text('Monday 15 Jun'), findsOneWidget);
    expect(find.text('Algebra'), findsOneWidget);
    expect(find.text('Biology'), findsNothing);
    expect(tester.getSize(find.byType(StudyStatistics)).height, height);

    await tester.tap(find.bySemanticsLabel('Monday 15 Jun, 30 min'));
    await tester.pumpAndSettle();
    expect(find.text('Monday 15 Jun'), findsNothing);
    expect(find.text('Biology'), findsOneWidget);
  });

  testWidgets('sliding over the columns changes the day, up to today', (
    tester,
  ) async {
    await addStudy(tester, 'a', DateTime(2026, 6, 15, 10), minutes: 30);
    await addStudy(tester, 'b', DateTime(2026, 6, 16, 10), minutes: 90);
    await _pump(tester);
    Offset column(int index) {
      final row = tester.getRect(find.byType(BarRow));
      return Offset(row.left + row.width / 7 * (index + 0.5), row.center.dy);
    }

    final finger = await tester.startGesture(column(0));
    await finger.moveTo(column(1));
    await tester.pumpAndSettle();
    expect(find.text('Tuesday 16 Jun'), findsOneWidget);
    expect(find.text('Algebra'), findsNothing);

    await finger.moveTo(column(0));
    await tester.pumpAndSettle();
    expect(find.text('Monday 15 Jun'), findsOneWidget);
    expect(find.text('Algebra'), findsOneWidget);

    await finger.moveTo(column(6));
    await tester.pumpAndSettle();
    expect(find.text('Monday 15 Jun'), findsOneWidget);
    await finger.up();

    await tester.tap(find.byTooltip('Previous week'));
    await tester.pumpAndSettle();
    expect(find.text('Monday 15 Jun'), findsNothing);
  });

  testWidgets('a column of the year is a month', (tester) async {
    await addStudy(tester, 'a', DateTime(2026, 2, 5, 10));
    await _pump(tester);
    await tester.tap(find.text('Year'));
    await tester.pumpAndSettle();
    expect(_bars(tester), 12);

    await tester.tap(find.bySemanticsLabel('February, 30 min'));
    await tester.pumpAndSettle();

    expect(find.text('February'), findsOneWidget);
    expect(find.text('Algebra'), findsOneWidget);
  });

  testWidgets('a study day under a minute is not zero', (tester) async {
    await tester.runAsync(
      () => Storage.addSession(
        courseId: 'a',
        startLocal: DateTime(2026, 6, 16, 10),
        endLocal: DateTime(2026, 6, 16, 10, 0, 40),
        kind: 'manual',
      ),
    );
    await _pump(tester);

    expect(find.text('< 1 min'), findsWidgets);
    expect(find.text('0 min'), findsNothing);
  });

  for (final language in ['ru', 'kk']) {
    testWidgets('large text fits 320 pt in $language', (tester) async {
      await addStudy(tester, 'a', DateTime(2026, 6, 15, 10), minutes: 599);
      await _pump(
        tester,
        language: language,
        brightness: Brightness.dark,
        textScale: 1.3,
        size: const Size(320, 1600),
      );

      expect(tester.takeException(), isNull);
    });
  }
}
