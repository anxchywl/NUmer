import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/history/history.dart';
import 'package:numer_app/features/study/statistics_screen.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/bar_row.dart';

import '../../time_zones/session_storage.dart';
import 'study_fakes.dart';

StudyState _state() => StudyState(
  courses: [
    studyCourse('a', name: 'Algebra'),
    studyCourse('b', name: 'Biology'),
    studyCourse('new', name: 'Newcomer'),
  ],
);

// the newcomer has no record, so it is studied now
FakeGrades _grades({String? past}) => grades(
  current: [gradedCourse('a')],
  earlier: [gradedCourse('b', semester: 'spring', letter: past)],
);

Future<void> _pump(
  WidgetTester tester,
  FakeGrades grades, {
  String? semester,
  StudyState? state,
  bool hasGpa = true,
  String language = 'en',
  double textScale = 1,
  Size size = const Size(390, 844),
}) => pumpStudy(
  tester,
  state ?? _state(),
  StatisticsScreen(semesterId: semester),
  grades: grades,
  hasGpa: hasGpa,
  language: language,
  textScale: textScale,
  size: size,
);

Future<void> _openHistory(WidgetTester tester) async {
  await tester.tap(find.byTooltip('History'));
  await tester.pumpAndSettle();
}

List<String> _rows(WidgetTester tester) => [
  for (final row in tester.widgetList<SessionRow>(find.byType(SessionRow)))
    row.title,
];

void main() {
  useSessionStorage();

  testWidgets('the current semester leaves out the earlier one', (
    tester,
  ) async {
    await addStudy(tester, 'a', daysAgo(0, 0, 1), minutes: 1);
    await addStudy(tester, 'b', daysAgo(0, 0, 3), minutes: 1);
    await addStudy(tester, 'new', daysAgo(0, 0, 5), minutes: 1);
    await addStudy(tester, 'gone', daysAgo(0, 0, 7), minutes: 1);
    await _pump(tester, _grades());

    expect(find.text('Fall 2026'), findsOneWidget);
    expect(find.text('Algebra'), findsOneWidget);
    expect(find.text('Newcomer'), findsOneWidget);
    expect(find.text('Biology'), findsNothing);

    await _openHistory(tester);
    expect(find.text('Fall 2026'), findsOneWidget);
    // a session whose course is missing stays reachable here
    expect(_rows(tester), ['Course', 'Newcomer', 'Algebra']);
  });

  testWidgets('an earlier semester opens where it was studied last', (
    tester,
  ) async {
    await addStudy(tester, 'a', daysAgo(0, 0, 1), minutes: 1);
    await addStudy(tester, 'b', daysAgo(800), minutes: 40);
    await addStudy(tester, 'gone', daysAgo(1), minutes: 1);
    await _pump(tester, _grades(), semester: 'spring');

    expect(find.text('Spring 2026'), findsOneWidget);
    for (final range in ['Month', 'Year', 'Week']) {
      expect(find.text('Biology'), findsOneWidget, reason: 'before $range');
      await tester.tap(find.text(range));
      await tester.pumpAndSettle();
    }
    expect(find.text('Biology'), findsOneWidget);
    expect(find.text('Algebra'), findsNothing);

    await _openHistory(tester);
    expect(_rows(tester), ['Biology']);
  });

  testWidgets('a semester without sessions says so on both pages', (
    tester,
  ) async {
    await addStudy(tester, 'a', daysAgo(1));
    await _pump(tester, _grades(), semester: 'spring');
    expect(find.text('No sessions yet'), findsOneWidget);

    await _openHistory(tester);
    expect(find.text('No sessions yet'), findsOneWidget);
    expect(find.byType(SessionRow), findsNothing);
  });

  testWidgets('a semester that is gone gives way to the current one', (
    tester,
  ) async {
    await addStudy(tester, 'a', daysAgo(1));
    await _pump(tester, _grades(), semester: 'removed');
    expect(find.text('Fall 2026'), findsOneWidget);
    await _openHistory(tester);
    expect(_rows(tester), ['Algebra']);
  });

  testWidgets('without the grades everything is counted', (tester) async {
    await addStudy(tester, 'a', daysAgo(1));
    await addStudy(tester, 'b', daysAgo(2));
    await _pump(tester, _grades(), semester: 'spring', hasGpa: false);
    expect(find.text('Spring 2026'), findsNothing);
    await _openHistory(tester);
    expect(_rows(tester), ['Algebra', 'Biology']);
  });

  testWidgets('a deleted course leaves the figures while they are open', (
    tester,
  ) async {
    final state = _state();
    await addStudy(tester, 'a', daysAgo(0, 0, 1), minutes: 1);
    await addStudy(tester, 'new', daysAgo(0, 0, 3), minutes: 1);
    await _pump(tester, _grades(), state: state);
    expect(find.text('Newcomer'), findsOneWidget);

    await state.removeCourse('new');
    await tester.pumpAndSettle();
    expect(find.text('Newcomer'), findsNothing);
    expect(find.text('Algebra'), findsOneWidget);
  });

  group('history', () {
    testWidgets('takes the place of the figures and gives it back', (
      tester,
    ) async {
      await addStudy(tester, 'a', daysAgo(0, 0, 1), minutes: 1);
      await _pump(tester, _grades());
      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      final bars = tester.widget<BarRow>(find.byType(BarRow)).values.length;

      await _openHistory(tester);
      expect(find.text('History'), findsOneWidget);
      expect(find.text('Statistics'), findsNothing);
      expect(find.byType(BarRow), findsNothing);
      expect(find.byType(StatisticsScreen), findsOneWidget);

      // back returns to the figures as they were
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Statistics'), findsOneWidget);
      expect(find.byType(SessionRow), findsNothing);
      expect(
        tester.widget<BarRow>(find.byType(BarRow)).values,
        hasLength(bars),
      );
    });

    testWidgets('goes with a swipe from the edge, not with a short one', (
      tester,
    ) async {
      await addStudy(tester, 'a', daysAgo(1));
      await _pump(tester, _grades());
      await _openHistory(tester);

      await tester.timedDragFrom(
        const Offset(5, 400),
        const Offset(60, 0),
        const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();
      expect(find.text('History'), findsOneWidget);

      await tester.timedDragFrom(
        const Offset(5, 400),
        const Offset(300, 0),
        const Duration(seconds: 1),
      );
      await tester.pumpAndSettle();
      expect(find.text('Statistics'), findsOneWidget);
    });

    testWidgets('a long one is left from its top', (tester) async {
      for (var day = 1; day <= 30; day++) {
        await addStudy(tester, 'a', daysAgo(day));
      }
      await _pump(tester, _grades());
      await _openHistory(tester);
      await tester.drag(find.byType(SessionRow).first, const Offset(0, -600));
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Statistics').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('added time', () {
    testWidgets('goes only to courses of the semester', (tester) async {
      await _pump(tester, _grades(), semester: 'spring');
      await _openHistory(tester);
      await tester.tap(find.byTooltip('Add time'));
      await tester.pumpAndSettle();

      expect(find.text('Biology'), findsOneWidget);
      expect(find.text('Algebra'), findsNothing);
    });

    testWidgets('is not offered once every course is completed', (
      tester,
    ) async {
      await _pump(tester, _grades(past: 'A'), semester: 'spring');
      await _openHistory(tester);
      expect(find.byTooltip('Add time'), findsNothing);
    });
  });

  for (final language in ['en', 'ru', 'kk']) {
    testWidgets('both titles fit 320 pt with large text in $language', (
      tester,
    ) async {
      await addStudy(tester, 'a', daysAgo(1));
      await _pump(
        tester,
        _grades(),
        language: language,
        textScale: 2,
        size: const Size(320, 568),
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byIcon(Icons.history));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final bar = tester.getRect(find.byType(AppBar));
      final name = const Term(
        2026,
        Season.fall,
      ).name(lookupAppLocalizations(Locale(language)));
      final scope = tester.getRect(find.text(name).last);
      expect(scope.bottom, lessThanOrEqualTo(bar.bottom));
      expect(scope.right, lessThanOrEqualTo(bar.right));
    });
  }
}
