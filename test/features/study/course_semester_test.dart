import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/study/course_sheet.dart';

import '../../time_zones/session_storage.dart';
import 'study_fakes.dart';

FakeGrades _grades() => grades(
  current: [gradedCourse('a')],
  earlier: [gradedCourse('old', semester: 'spring')],
)..halves['a'] = CourseHalf.time;

Future<void> _open(
  WidgetTester tester,
  FakeGrades grades, {
  bool hasGpa = true,
}) async {
  final state = StudyState(courses: [studyCourse('a', name: 'Algebra')]);
  await pumpStudy(
    tester,
    state,
    Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => openCourseSheet(context, state.courses.single),
          child: const Text('open'),
        ),
      ),
    ),
    grades: grades,
    hasGpa: hasGpa,
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  useSessionStorage();

  testWidgets('the edit form moves the course to another semester', (
    tester,
  ) async {
    final marks = _grades();
    await _open(tester, marks);
    await tester.tap(find.byTooltip('Edit course'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fall 2026'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('Spring 2026'));
    await tester.pumpAndSettle();
    expect(find.text('Algebra'), findsOneWidget);
    expect(find.text('Spring 2026'), findsOneWidget);

    // nothing is moved before the form is saved
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(marks.moved, isEmpty);
    await tester.tap(find.byTooltip('Edit course'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fall 2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spring 2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();
    expect(marks.moved, {'a': 'spring'});
    expect(find.byTooltip('Edit course'), findsOneWidget);
  });

  testWidgets('the semester is only shown with grades', (tester) async {
    await _open(tester, _grades(), hasGpa: false);
    await tester.tap(find.byTooltip('Edit course'));
    await tester.pumpAndSettle();
    expect(find.text('Semester'), findsNothing);
  });
}
