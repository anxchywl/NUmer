import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/storage.dart';
import 'package:numer_app/features/history/history.dart';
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

  testWidgets('the periods change and go back and forward', (tester) async {
    await addStudy(tester, 'a', DateTime(2026, 6, 9, 10));
    await _pump(tester);
    expect(find.text('This week'), findsOneWidget);

    await tester.tap(find.byTooltip('Next week'), warnIfMissed: false);
    await tester.tap(find.byTooltip('Previous week'));
    await tester.pumpAndSettle();
    expect(find.text('8 - 14 Jun'), findsOneWidget);
    expect(find.text('Algebra'), findsOneWidget);

    await tester.tap(find.byTooltip('Next week'));
    await tester.pumpAndSettle();
    expect(find.text('This week'), findsOneWidget);

    await tester.tap(find.text('Month'));
    await tester.pumpAndSettle();
    expect(_bars(tester), 30);
  });

  testWidgets('a month of the year opens as a month', (tester) async {
    await addStudy(tester, 'a', DateTime(2026, 2, 5, 10));
    await _pump(tester);
    await tester.tap(find.text('Year'));
    await tester.pumpAndSettle();
    expect(_bars(tester), 12);

    await tester.tap(find.bySemanticsLabel('February, 30 min'));
    await tester.pumpAndSettle();

    expect(find.text('February 2026'), findsOneWidget);
    expect(_bars(tester), 28);
  });

  testWidgets('a day opens in the history, a coming one does not', (
    tester,
  ) async {
    await addStudy(tester, 'a', DateTime(2026, 6, 15, 10));
    await _pump(tester);

    await tester.tap(find.bySemanticsLabel(RegExp('^Saturday 20 Jun')));
    await tester.pumpAndSettle();
    expect(find.byType(HistoryScreen), findsNothing);

    await tester.tap(find.bySemanticsLabel(RegExp('^Monday 15 Jun')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<HistoryScreen>(find.byType(HistoryScreen)).startLocal,
      DateTime(2026, 6, 15),
    );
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
    expect(find.text('Tuesday, <\u00a01\u00a0min'), findsOneWidget);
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
