import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/history/history.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:numer_app/features/stats/stats.dart';
import 'package:numer_app/features/study/course_sheet.dart';
import 'package:numer_app/features/study/semester_chooser.dart';
import 'package:numer_app/features/study/semester_line.dart';
import 'package:numer_app/features/study/study.dart';
import 'package:numer_app/features/study/study_sections.dart';
import 'package:numer_ui/numer_ui.dart';

import '../../time_zones/session_storage.dart';
import 'study_fakes.dart';

final _other = ModuleDescriptor(
  id: 'other',
  title: (_) => 'Other',
  subtitle: (_) => 'Something else',
  icon: Icons.circle,
  section: ModuleSection.study,
  flagId: 'other',
  builder: (_) => const NumerModuleScaffold(title: 'Other', body: SizedBox()),
);

StudyState _state() => StudyState(
  courses: [
    studyCourse('a', name: 'Algebra'),
    studyCourse('b', name: 'Biology'),
    studyCourse('old', name: 'Calculus I'),
  ],
);

FakeGrades _grades() => grades(
  goal: 3.5,
  current: [gradedCourse('a', letter: 'A')],
  earlier: [gradedCourse('old', semester: 'spring', letter: 'B+')],
);

Future<void> _pump(
  WidgetTester tester,
  StudyState state, {
  List<ModuleDescriptor> modules = const [gradusModule],
  List<ModuleDescriptor>? opened,
  FakeGrades? grades,
  String language = 'en',
  Brightness brightness = Brightness.light,
  double textScale = 1,
  Size size = const Size(390, 1200),
}) => pumpStudy(
  tester,
  state,
  StudyScreen(modules: modules, onOpenModule: (module) => opened?.add(module)),
  grades: grades,
  hasGpa: modules.contains(gradusModule),
  language: language,
  brightness: brightness,
  textScale: textScale,
  size: size,
);

void main() {
  useSessionStorage();

  testWidgets('a new user sees one plain line', (tester) async {
    await _pump(tester, StudyState(courses: []));

    expect(find.text('No courses yet'), findsOneWidget);
    expect(find.byTooltip('Add course'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    expect(find.byType(NumerRow), findsNothing);
    expect(find.text('History'), findsNothing);
    expect(find.byType(GpaSection), findsNothing);
    expect(find.byType(StudyStatistics), findsNothing);
  });

  testWidgets('without courses old sessions bring no statistics', (
    tester,
  ) async {
    await addStudy(tester, 'gone', daysAgo(3));
    await _pump(tester, StudyState(courses: []));

    expect(find.text('No courses yet'), findsOneWidget);
    expect(find.byType(StudyStatistics), findsNothing);
  });

  testWidgets('nothing is said while the courses still load', (tester) async {
    await _pump(tester, StudyState(courses: [])..isHydrated = false);

    expect(find.text('No courses yet'), findsNothing);
  });

  testWidgets('gpa, then the courses, then statistics', (tester) async {
    await addStudy(tester, 'a', daysAgo(1));
    await _pump(tester, _state(), grades: _grades());

    expect(find.text('4.00'), findsOneWidget);
    expect(find.textContaining('Target'), findsNothing);
    expect(find.byType(SessionRow), findsNothing);
    final credits = find.descendant(
      of: find.byType(GpaSection),
      matching: find.text('6 credits'),
    );
    final order = [
      for (final part in [
        find.text('4.00'),
        credits,
        find.text('Courses'),
        find.text('Algebra').first,
        find.text('Statistics'),
        find.text('This week'),
      ])
        tester.getTopLeft(part).dy,
    ];
    expect(order, [...order]..sort());
    expect(tester.getCenter(credits).dx, 195);
    // the course of an earlier semester is left out
    expect(find.text('Calculus I'), findsNothing);
    expect(find.text('Biology'), findsOneWidget);
    expect(find.byType(NumerRow), findsNothing);
  });

  testWidgets('without the gpa module no grade is left', (tester) async {
    await addStudy(tester, 'a', daysAgo(0));
    await _pump(tester, _state(), modules: const [], grades: _grades());

    expect(find.byType(GpaSection), findsNothing);
    expect(find.text('Calculus I'), findsOneWidget);
    expect(find.text('A'), findsNothing);
  });

  testWidgets('every course shows when the current semester has none', (
    tester,
  ) async {
    await _pump(
      tester,
      StudyState(courses: [studyCourse('old', name: 'Calculus I')]),
      grades: grades(
        current: [gradedCourse('elsewhere')],
        earlier: [gradedCourse('old', semester: 'spring', letter: 'B+')],
      ),
    );

    expect(find.text('Calculus I'), findsOneWidget);
  });

  testWidgets('without grades the gpa stays reachable as a row', (
    tester,
  ) async {
    final opened = <ModuleDescriptor>[];
    await _pump(tester, _state(), opened: opened);
    expect(find.byType(GpaSection), findsNothing);

    await tester.tap(find.widgetWithText(NumerRow, 'GPA'));
    await tester.pumpAndSettle();

    expect(find.byType(GpaScreen), findsOneWidget);
    expect(opened, isEmpty);
  });

  testWidgets('another study module is a row at the bottom', (tester) async {
    final opened = <ModuleDescriptor>[];
    await _pump(
      tester,
      _state(),
      modules: [gradusModule, _other],
      opened: opened,
      grades: _grades(),
    );

    expect(find.byType(NumerRow), findsOneWidget);
    await tester.tap(find.text('Other'));

    expect(opened, [_other]);
  });

  testWidgets('statistics wait for the first session', (tester) async {
    await _pump(tester, _state());
    expect(find.text('Statistics'), findsNothing);

    await addStudy(tester, 'a', daysAgo(0));
    await tester.pumpAndSettle();
    expect(find.text('Statistics'), findsOneWidget);
    expect(find.text('Week'), findsOneWidget);
  });

  testWidgets('the gpa opens the gpa and its semesters the module', (
    tester,
  ) async {
    final opened = <ModuleDescriptor>[];
    await _pump(tester, _state(), opened: opened, grades: _grades());

    await tester.tap(find.byType(GpaSection));
    await tester.pumpAndSettle();
    final page = tester.widget<GpaScreen>(find.byType(GpaScreen));
    final context = tester.element(find.byType(GpaScreen));
    page.onEditSemesters(context);
    expect(opened, [gradusModule]);

    page.onOpenCourse(context, 'old');
    await tester.pumpAndSettle();
    final sheet = tester.widget<CourseSheet>(find.byType(CourseSheet));
    expect((sheet.course.id, sheet.isGrades), ('old', true));
  });

  testWidgets('a course row opens the course', (tester) async {
    await addStudy(tester, 'b', daysAgo(1));
    await _pump(tester, _state(), grades: _grades());

    await tester.tap(find.text('Biology').first);
    await tester.pumpAndSettle();
    expect(tester.widget<CourseSheet>(find.byType(CourseSheet)).course.id, 'b');
  });

  testWidgets('the running session opens its course', (tester) async {
    final state = _state()..stopwatchRunning = {'b': true};
    await _pump(tester, state, grades: _grades());

    await tester.tap(
      find.descendant(
        of: find.byType(ActiveSessionBar),
        matching: find.text('Biology'),
      ),
    );
    // the clock of the session keeps ticking, so nothing settles
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(tester.widget<CourseSheet>(find.byType(CourseSheet)).course.id, 'b');
  });

  testWidgets('the rows at the bottom start where the rest does', (
    tester,
  ) async {
    await _pump(tester, _state(), grades: noGrades());

    final edge = tester.getTopLeft(find.text('Courses')).dx;
    expect(edge, 18);
    for (final title in ['GPA']) {
      expect(tester.getTopLeft(find.text(title)).dx, edge, reason: title);
    }
  });

  testWidgets('the pushed pages have their title by the arrow', (tester) async {
    await _pump(tester, _state(), grades: noGrades());
    for (final (row, title) in [
      (find.text('GPA'), 'GPA'),
      (find.byTooltip('History'), 'History'),
    ]) {
      await tester.tap(row);
      await tester.pumpAndSettle();
      final bar = find.byType(AppBar);
      Finder inBar(Finder finder) => find.descendant(of: bar, matching: finder);

      expect(
        tester.getTopLeft(inBar(find.text(title))).dx,
        tester.getTopLeft(bar).dx + kToolbarHeight,
        reason: title,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('the header opens the history', (tester) async {
    await _pump(tester, _state());

    await tester.tap(find.byTooltip('History'));
    await tester.pumpAndSettle();

    expect(find.byType(HistoryScreen), findsOneWidget);
  });

  testWidgets('the header adds a course', (tester) async {
    await _pump(tester, _state());

    await tester.tap(find.byTooltip('Add course'));
    await tester.pumpAndSettle();

    expect(find.byType(AddCourseSheet), findsOneWidget);
  });

  group('semesters', () {
    final title = find.descendant(
      of: find.byType(SemesterTitle),
      matching: find.text('Fall 2026'),
    );
    Finder stop(String name) => find.descendant(
      of: find.byType(SemesterLine),
      matching: find.text(name),
    );

    testWidgets('a pick shows its courses and folds the line', (tester) async {
      await addStudy(tester, 'old', daysAgo(100), minutes: 90);
      await addStudy(tester, 'old', daysAgo(90));
      await addStudy(tester, 'a', daysAgo(0));
      final grades = _grades();
      await _pump(tester, _state(), grades: grades);

      await tester.tap(title);
      await tester.pumpAndSettle();
      await tester.tap(stop('Spring 2026'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(SemesterLine), findsOneWidget);
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      await tester.pumpAndSettle(const Duration(seconds: 1));

      expect(find.byType(SemesterLine), findsNothing);
      expect(find.text('Spring 2026'), findsOneWidget);
      expect(find.text('3.33'), findsOneWidget);
      expect(find.text('Whole semester'), findsOneWidget);
      expect(find.byType(StudyStatistics), findsNothing);
      expect(find.text('Calculus I'), findsOneWidget);
      expect(find.text('2\u00a0h'), findsOneWidget);
      expect(find.text('Algebra'), findsNothing);
      // looking back changes no setting
      expect(grades.semesterChoices, isEmpty);
    });

    testWidgets('a tap outside folds the line and keeps the semester', (
      tester,
    ) async {
      await _pump(tester, _state(), grades: _grades());
      for (final spot in [const Offset(195, 700), tester.getCenter(title)]) {
        await tester.tap(title);
        await tester.pumpAndSettle();
        expect(find.byType(SemesterLine), findsOneWidget);
        await tester.tapAt(spot);
        await tester.pumpAndSettle();
        expect(find.byType(SemesterLine), findsNothing);
      }
      expect(title, findsOneWidget);
      expect(find.text('Algebra'), findsOneWidget);
    });

    testWidgets('the finger slides from one semester to the next', (
      tester,
    ) async {
      await _pump(tester, _state(), grades: _grades());
      await tester.tap(title);
      await tester.pumpAndSettle();

      await tester.drag(stop('Fall 2026'), const Offset(-200, 0));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Spring 2026'), findsNWidgets(2));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(find.byType(SemesterLine), findsNothing);
    });

    testWidgets('one semester is only a name', (tester) async {
      await _pump(
        tester,
        _state(),
        grades: grades(current: [gradedCourse('a', letter: 'A')]),
      );

      expect(title, findsOneWidget);
      expect(find.byIcon(Icons.keyboard_arrow_down), findsNothing);
    });

    testWidgets('without grades the tab keeps its name', (tester) async {
      await _pump(tester, _state());

      expect(find.byType(SemesterTitle), findsNothing);
      expect(find.text('Study'), findsOneWidget);
    });
  });

  for (final language in ['en', 'ru', 'kk']) {
    testWidgets('large text fits 320 pt in dark in $language', (tester) async {
      await addStudy(tester, 'a', daysAgo(0), minutes: 599);
      await _pump(
        tester,
        _state(),
        grades: _grades(),
        language: language,
        brightness: Brightness.dark,
        textScale: 1.3,
        size: const Size(320, 700),
      );

      expect(tester.takeException(), isNull);
    });
  }
}
