import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/features/history/widgets/add_time_sheet.dart';
import 'package:numer_app/features/history/widgets/course_cards.dart';

import '../study/study_fakes.dart';

final _day = DateTime(2026, 5, 4);

class _Sessions extends StudyState {
  _Sessions({this.overlaps = false, List<Course>? courses})
    : super(
        courses:
            courses ??
            [
              studyCourse('a', name: 'Algebra'),
              studyCourse('b', name: 'Biology'),
            ],
      );

  final bool overlaps;
  final saved = <(String, DateTime, DateTime)>[];

  @override
  Future<void> addManualSession({
    required String courseId,
    required DateTime start,
    required DateTime end,
  }) async {
    if (overlaps) throw SessionOverlapException('overlap');
    saved.add((courseId, start, end));
  }
}

Future<void> _open(
  WidgetTester tester,
  _Sessions state, {
  DateTime? day,
  DateTime? now,
  FakeGrades? grades,
  String language = 'en',
  double textScale = 1,
  Size size = const Size(390, 844),
}) async {
  await pumpStudy(
    tester,
    state,
    Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            builder: (_) => AddTimeSheet(
              day: day,
              clock: () => now ?? DateTime(2026, 5, 6, 14, 20),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    ),
    grades: grades,
    language: language,
    textScale: textScale,
    size: size,
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

Future<void> _save(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(FilledButton, 'Save'));
  await tester.pumpAndSettle();
}

// the edge of the next card beside the chosen one
Future<void> _tapNext(WidgetTester tester) async {
  final cards = tester.getRect(find.byType(PageView));
  await tester.tapAt(cards.centerRight - const Offset(8, 0));
  await tester.pumpAndSettle();
}

bool _maySave(WidgetTester tester) =>
    tester
        .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
        .onPressed !=
    null;

Future<void> _turn(WidgetTester tester, String row, int minutes) async {
  await tester.tap(find.text(row));
  await tester.pumpAndSettle();
  tester.widget<NumerTimeWheel>(find.byType(NumerTimeWheel)).onChanged(minutes);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Done'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('today ends now and starts an hour before', (tester) async {
    final state = _Sessions();
    await _open(tester, state);
    await _tapNext(tester);
    await _save(tester);

    final day = DateTime(2026, 5, 6);
    expect(state.saved, [
      (
        'b',
        day.add(const Duration(hours: 13, minutes: 20)),
        day.add(const Duration(hours: 14, minutes: 20)),
      ),
    ]);
    expect(find.text('Time added to Biology'), findsOneWidget);
    expect(find.byType(AddTimeSheet), findsNothing);
  });

  testWidgets('just after midnight the session starts at midnight', (
    tester,
  ) async {
    final state = _Sessions();
    await _open(tester, state, now: DateTime(2026, 5, 6, 0, 20));
    await _save(tester);

    expect(state.saved.single.$2, DateTime(2026, 5, 6));
  });

  testWidgets('the times are turned in place', (tester) async {
    final state = _Sessions();
    await _open(tester, state, day: _day);
    await _turn(tester, 'Start', 9 * 60 + 30);
    await _turn(tester, 'End', 10 * 60 + 15);
    await _save(tester);

    expect(state.saved, [
      ('a', DateTime(2026, 5, 4, 9, 30), DateTime(2026, 5, 4, 10, 15)),
    ]);
  });

  testWidgets('an end before the start or ahead of now is not saved', (
    tester,
  ) async {
    await _open(tester, _Sessions());
    expect(_maySave(tester), isTrue);

    await _turn(tester, 'End', 9 * 60);
    expect(_maySave(tester), isFalse);

    expect(find.byType(NumerTimeWheel), findsNothing);
    await _turn(tester, 'End', 15 * 60);
    expect(_maySave(tester), isFalse);
  });

  testWidgets('an end past midnight belongs to the next day', (tester) async {
    for (final (end, day, minute) in [(0, 5, 0), (45, 5, 45)]) {
      final state = _Sessions();
      await _open(tester, state, day: _day);
      await _turn(tester, 'Start', 23 * 60);
      await _turn(tester, 'End', end);
      await _save(tester);

      expect(state.saved, [
        ('a', DateTime(2026, 5, 4, 23), DateTime(2026, 5, day, 0, minute)),
      ]);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a night is not longer than twelve hours nor ahead of now', (
    tester,
  ) async {
    await _open(tester, _Sessions(), day: _day);
    await _turn(tester, 'Start', 20 * 60);
    await _turn(tester, 'End', 8 * 60);
    expect(_maySave(tester), isTrue);
    await _turn(tester, 'End', 8 * 60 + 1);
    expect(_maySave(tester), isFalse);
    await _turn(tester, 'End', 20 * 60);
    expect(_maySave(tester), isFalse);
    await tester.pumpWidget(const SizedBox());

    // the next morning is still to come
    await _open(
      tester,
      _Sessions(),
      day: DateTime(2026, 5, 5),
      now: DateTime(2026, 5, 6, 6),
    );
    await _turn(tester, 'Start', 22 * 60);
    await _turn(tester, 'End', 7 * 60);
    expect(_maySave(tester), isFalse);
    await _turn(tester, 'End', 6 * 60);
    expect(_maySave(tester), isTrue);
  });

  testWidgets('a changed value stands alone with its name in the middle', (
    tester,
  ) async {
    await _open(tester, _Sessions());
    expect(tester.getCenter(find.text('Add time')).dx, 195);
    final start = tester.getCenter(find.text('Start'));

    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.text('Start')).dx, 195);
    expect(start.dx, lessThan(100));
    for (final other in ['Add time', 'Date', 'End', 'Algebra', 'Save']) {
      expect(find.text(other), findsNothing, reason: other);
    }

    // back leaves the value first and the sheet after it
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.text('Start')), start);
    expect(find.text('Algebra'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(AddTimeSheet), findsNothing);
  });

  testWidgets('the cards keep their course while a value is changed', (
    tester,
  ) async {
    final state = _Sessions();
    await _open(tester, state, day: _day);
    await tester.drag(find.text('Algebra'), const Offset(-250, 0));
    await tester.pumpAndSettle();
    await _turn(tester, 'Start', 9 * 60);
    expect(
      tester.getSemantics(find.byType(CourseCards)),
      containsSemantics(value: 'Biology'),
    );
    await _save(tester);
    expect(state.saved.single.$1, 'b');
  });

  testWidgets(
    'a tap brings the next course, after the last course comes the first',
    (tester) async {
      final state = _Sessions();
      await _open(tester, state, day: _day);
      for (final next in ['Biology', 'Algebra']) {
        await _tapNext(tester);
        expect(
          tester.getSemantics(find.byType(CourseCards)),
          containsSemantics(value: next, hasTapAction: true),
        );
      }
      await _save(tester);
      expect(state.saved.single.$1, 'a');
    },
  );

  testWidgets('a course that goes leaves the cards on another one', (
    tester,
  ) async {
    final state = _Sessions();
    await _open(tester, state, day: _day);
    await _tapNext(tester);
    await state.removeCourse('b');
    await tester.pumpAndSettle();
    await _save(tester);
    expect(state.saved.single.$1, 'a');
    expect(tester.takeException(), isNull);
  });

  testWidgets('the calendar opens in place and folds after the pick', (
    tester,
  ) async {
    final state = _Sessions();
    await _open(tester, state, day: _day);
    await tester.tap(find.text('Date'));
    await tester.pumpAndSettle();
    tester
        .widget<HabitDatePane>(find.byType(HabitDatePane))
        .onPick(DateTime(2026, 5, 2));
    await tester.pumpAndSettle();
    await _save(tester);

    expect(state.saved.single.$2, DateTime(2026, 5, 2, 11));
  });

  testWidgets('an overlapping range reports it and stays open', (tester) async {
    final state = _Sessions(overlaps: true);
    await _open(tester, state, day: _day);
    await _save(tester);

    expect(find.textContaining('already studied'), findsOneWidget);
    expect(find.byType(AddTimeSheet), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('time of a running session is not added twice', (tester) async {
    final state = _Sessions()
      ..stopwatchRunning = {'a': true}
      ..stopwatchStart = {'a': DateTime(2026, 5, 6, 14)};
    await _open(tester, state);
    expect(find.text('14:00'), findsOneWidget);

    await _turn(tester, 'End', 14 * 60 + 10);
    await _save(tester);
    expect(state.saved, isEmpty);
    expect(find.textContaining('already studied'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a completed course takes no more time', (tester) async {
    await _open(
      tester,
      _Sessions(),
      grades: grades(current: [gradedCourse('a', letter: 'A')]),
    );

    expect(find.text('Algebra'), findsNothing);
    expect(find.text('Biology'), findsOneWidget);
  });

  testWidgets('without courses nothing can be saved', (tester) async {
    await _open(tester, _Sessions(courses: []));

    expect(_maySave(tester), isFalse);
  });

  for (final language in ['ru', 'kk']) {
    testWidgets('fits 320 pt with large text in $language', (tester) async {
      await _open(
        tester,
        _Sessions(),
        language: language,
        textScale: 1.3,
        size: const Size(320, 700),
      );

      expect(tester.takeException(), isNull);
    });
  }
}
