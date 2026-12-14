import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradus_feature/gradus_feature.dart' as gradus;
import 'package:numer_app/core/data/storage/grade_storage.dart';
import 'package:numer_app/features/courses/course_credits.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/courses/widgets/course_swatches.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../../time_zones/session_storage.dart';
import '../study/study_fakes.dart';
import 'course_form_harness.dart';

Course _course(double? credits) => Course(
  id: 'a',
  name: 'Algebra',
  day: 'Tue',
  start: '11:00',
  end: '12:15',
  colorValue: courseColorChoices.first.toARGB32(),
  credits: credits,
  expLevel: 4,
  sortOrder: 7,
  hiddenFromLeaderboard: true,
);

Future<StudyState> _open(WidgetTester tester, double? credits) async {
  final state = StudyState(courses: [_course(credits)]);
  await pumpStudy(
    tester,
    state,
    Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => showEditForm(context, state.courses.single),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return state;
}

Future<void> _step(WidgetTester tester, String label) async {
  await tester.tap(find.bySemanticsLabel(label));
  await tester.pumpAndSettle();
}

Future<void> _save(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Save'));
  await tester.pumpAndSettle();
}

Future<void> _grade(WidgetTester tester) => tester.runAsync(
  () => GradeStorage.putCourseGrade(
    courseId: 'a',
    semesterId: 'fall',
    gradeLetter: 'A',
    assignments: const [],
  ),
);

void main() {
  useSessionStorage();

  test('steps to whole credits and stops at the limits', () {
    double? step(double from, int by, {bool hasGrades = false}) =>
        stepCredits(from, by, hasGrades: hasGrades);

    expect(maxCourseCredits, gradus.Course.maximumCredits);
    expect(step(0, 1), 1);
    expect(step(7.5, 1), 8);
    expect(step(7.5, -1), 7);
    expect(step(23.5, 1), 24);
    expect(step(24, 1), isNull);
    expect(step(30, 1), isNull);
    expect(step(30, -1), 24);
    expect(step(1, -1), 0);
    expect(step(0, -1), isNull);
    expect(step(1, -1, hasGrades: true), isNull);
    expect(step(0.5, -1, hasGrades: true), isNull);
  });

  testWidgets('a course without credits gets them', (tester) async {
    final state = await _open(tester, null);
    await _step(tester, 'More credits');
    await _step(tester, 'More credits');
    expect(find.text('2'), findsOneWidget);
    await _save(tester);

    expect(state.updated.single.toJson(), {
      ..._course(null).toJson(),
      'credits': 2.0,
    });
  });

  testWidgets('credits left alone are saved as they were', (tester) async {
    for (final credits in [null, 6.25, 30.0]) {
      final state = await _open(tester, credits);
      if (credits == 6.25) expect(find.text('6.25'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Topology');
      await _save(tester);

      expect(state.updated.single.toJson(), {
        ..._course(credits).toJson(),
        'name': 'Topology',
      });
    }
  });

  testWidgets('a course with grades keeps at least one credit', (tester) async {
    await _grade(tester);
    final state = await _open(tester, 2);
    await _step(tester, 'Fewer credits');
    await _step(tester, 'Fewer credits');
    await _save(tester);

    expect(state.updated.single.credits, 1);
    expect(GradeStorage.hasCourseGrade('a'), isTrue);
  });

  testWidgets('a grade that arrives meanwhile keeps the credits', (
    tester,
  ) async {
    final state = await _open(tester, 1);
    await _step(tester, 'Fewer credits');
    expect(find.text('0'), findsOneWidget);
    await _grade(tester);
    await _save(tester);

    expect(state.updated.single.credits, 1);
  });

  testWidgets('the colours have names and room for a finger', (tester) async {
    final state = await _open(tester, 6);
    for (final label in ['Red', 'Blue', 'Pink', 'Custom color']) {
      expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
      expect(
        tester.getSize(find.bySemanticsLabel(label)),
        const Size.square(48),
        reason: label,
      );
    }
    await _step(tester, 'Blue');
    await _save(tester);

    expect(state.updated.single.colorValue, courseColorChoices[4].toARGB32());
  });

  test('every colour has a name in every language', () {
    for (final language in ['en', 'ru', 'kk']) {
      final l10n = lookupAppLocalizations(Locale(language));
      final names = {for (final n in courseColorNames) l10n.courseColorName(n)};
      expect(names, hasLength(courseColorChoices.length), reason: language);
      expect(names, isNot(contains('')), reason: language);
    }
  });

  testWidgets('what changed under the open sheet is kept', (tester) async {
    final state = await _open(tester, 6);
    state.change(
      () => state.courses = [
        state.courses.single.copyWith(sortOrder: 2, credits: 8),
      ],
    );
    await _save(tester);

    expect(state.updated.single.sortOrder, 2);
    expect(state.updated.single.credits, 8);
  });
}
