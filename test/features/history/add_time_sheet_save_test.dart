import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/features/history/widgets/add_time_sheet.dart';
import 'package:numer_app/shared/widgets/time_wheel.dart';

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

bool _maySave(WidgetTester tester) =>
    tester
        .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
        .onPressed !=
    null;

Future<void> _turn(WidgetTester tester, String row, int minutes) async {
  await tester.tap(find.text(row));
  await tester.pumpAndSettle();
  tester.widget<TimeWheel>(find.byType(TimeWheel)).onChanged(minutes);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('today ends now and starts an hour before', (tester) async {
    final state = _Sessions();
    await _open(tester, state);
    await tester.tap(find.text('Biology'));
    await tester.pumpAndSettle();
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

    await tester.tap(find.text('End'));
    await tester.pumpAndSettle();
    expect(find.byType(TimeWheel), findsNothing);
    await _turn(tester, 'End', 15 * 60);
    expect(_maySave(tester), isFalse);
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
