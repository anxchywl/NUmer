import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/schedule/widgets/courses_sheet.dart';

import 'schedule_fixture.dart';
import 'schedule_widget_fixture.dart';

void main() {
  testWidgets(
    'a broad search builds only nearby rows and reaches the last course',
    (tester) async {
      final courses = List.generate(
        150,
        (i) => course('TEST ${100 + i}', {
          'L': [
            section('1L', [meet(1, 540, 590)]),
          ],
        }),
      );
      await openSchedule(tester, shown: timetable([term(courses)]));
      await tester.tap(find.byTooltip('Build'));
      await tester.pumpAndSettle();
      final field = find.byType(TextField);
      await tester.enterText(field, 'test');
      await tester.pumpAndSettle();
      expect(find.text('TEST 100'), findsOneWidget);
      expect(find.text('TEST 150'), findsNothing);
      expect(find.text('TEST 249'), findsNothing);

      await tester.scrollUntilVisible(
        find.text('TEST 249'),
        400,
        scrollable: find.descendant(
          of: find.byType(CoursesSheet),
          matching: find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('TEST 100'), findsNothing);
      await tester.tap(find.text('TEST 249'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Add'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.enterText(field, 'absent');
      await tester.pumpAndSettle();
      expect(find.text('Nothing found'), findsOneWidget);
      await tester.enterText(field, 'test 100');
      await tester.pumpAndSettle();
      expect(find.text('TEST 100'), findsOneWidget);
      expect(find.text('TEST 101'), findsNothing);
    },
  );

  testWidgets(
    'the search scroll closes on a pull and fits above the keyboard',
    (tester) async {
      await openSchedule(tester, size: const Size(320, 568), scale: 1.3);
      await tester.tap(find.byTooltip('Build'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '161');
      tester.view.viewInsets = const FakeViewPadding(bottom: 250);
      await tester.pumpAndSettle();
      expect(find.text('Courses'), findsNothing);
      expect(find.text('MATH 161'), findsOneWidget);
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      await tester.drag(find.text('Courses'), const Offset(0, 300));
      await tester.pumpAndSettle();
      expect(find.byType(CoursesSheet), findsNothing);
    },
  );
}
