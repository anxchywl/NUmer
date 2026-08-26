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
import 'package:numer_app/features/study/statistics_screen.dart';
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

    expect(find.text('Nothing yet'), findsOneWidget);
    expect(find.byTooltip('Add course'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    expect(find.byType(NumerRow), findsNothing);
    expect(find.byType(GpaSection), findsNothing);
  });

  testWidgets('nothing is said while the courses still load', (tester) async {
    await _pump(tester, StudyState(courses: [])..isHydrated = false);

    expect(find.text('Nothing yet'), findsNothing);
  });

  testWidgets('gpa, then the courses with their grades', (tester) async {
    await addStudy(tester, 'a', daysAgo(1));
    await _pump(tester, _state(), grades: _grades());

    final gpa = find.descendant(
      of: find.byType(GpaSection),
      matching: find.text('4.00'),
    );
    Finder inList(String text) => find.descendant(
      of: find.byType(CourseListSliver),
      matching: find.text(text),
    );
    expect(gpa, findsOneWidget);
    expect(find.textContaining('Target'), findsNothing);
    expect(find.byType(SessionRow), findsNothing);
    final credits = find.descendant(
      of: find.byType(GpaSection),
      matching: find.text('6 credits'),
    );
    final order = [
      for (final part in [
        gpa,
        credits,
        find.text('Courses'),
        find.text('Algebra').first,
      ])
        tester.getTopLeft(part).dy,
    ];
    expect(order, [...order]..sort());
    expect(tester.getCenter(credits).dx, 195);
    // the course of an earlier semester is left out
    expect(find.text('Calculus I'), findsNothing);
    expect(find.text('Biology'), findsOneWidget);
    expect(inList('A'), findsOneWidget);
    expect(inList('4.00'), findsOneWidget);
    expect(inList('In progress'), findsOneWidget);
    expect(find.byType(StudyStatistics), findsNothing);
    expect(find.byType(NumerRow), findsNothing);
  });

  testWidgets('without the gpa module no grade is left', (tester) async {
    await addStudy(tester, 'a', daysAgo(0));
    await _pump(tester, _state(), modules: const [], grades: _grades());

    expect(find.byType(GpaSection), findsNothing);
    expect(find.text('Calculus I'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(CourseListSliver),
        matching: find.text('A'),
      ),
      findsNothing,
    );
    expect(find.text('In progress'), findsNothing);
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

    expect(opened, [gradusModule]);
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

  testWidgets('the gpa opens the calculator', (tester) async {
    final opened = <ModuleDescriptor>[];
    await _pump(tester, _state(), opened: opened, grades: _grades());

    await tester.tap(find.byType(GpaSection));
    await tester.pumpAndSettle();
    expect(opened, [gradusModule]);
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

  testWidgets('statistics have their own page with the history', (
    tester,
  ) async {
    await _pump(tester, _state());
    await tester.tap(find.byTooltip('Statistics'));
    await tester.pumpAndSettle();
    expect(find.byType(StatisticsScreen), findsOneWidget);
    expect(find.text('No sessions yet'), findsOneWidget);

    await addStudy(tester, 'a', daysAgo(0));
    await tester.pumpAndSettle();
    expect(find.byType(StudyStatistics), findsOneWidget);
    expect(find.text('Statistics'), findsOneWidget);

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
      expect(find.text('3.33'), findsNWidgets(2));
      expect(find.text('Calculus I'), findsOneWidget);
      expect(find.text('B+'), findsNWidgets(2));
      expect(find.text('Algebra'), findsNothing);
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

    testWidgets('one semester opens too and another is added in place', (
      tester,
    ) async {
      final store = grades(current: [gradedCourse('a', letter: 'A')]);
      await _pump(tester, _state(), grades: store);

      await tester.tap(title);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Add semester'));
      await tester.pumpAndSettle();
      expect(find.byType(SemesterLine), findsNothing);
      expect(find.text('2027'), findsOneWidget);
      await tester.tap(find.byTooltip('Previous year'));
      await tester.tap(find.byTooltip('Next year'));
      await tester.pump();
      await tester.tap(find.byTooltip('Add'));
      await tester.pumpAndSettle();

      expect(find.text('Spring 2027'), findsOneWidget);
      final nothing = tester.getCenter(find.text('Nothing yet'));
      expect(nothing.dx, 195);
      expect(nothing.dy, inInclusiveRange(560, 620));
      expect(find.text('Courses'), findsNothing);
      expect(find.byType(GpaSection), findsNothing);
      expect(find.text('Algebra'), findsNothing);

      await tester.tap(find.byTooltip('Add course'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Logic');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save').last);
      await tester.pumpAndSettle();
      expect(store.placed.values, ['Spring 2027']);
      expect(find.text('Logic'), findsOneWidget);
    });

    testWidgets('removing asks first and names what goes with it', (
      tester,
    ) async {
      final store = _grades();
      await _pump(tester, _state(), grades: store);

      Future<void> ask() async {
        await tester.tap(title);
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Remove semester'));
        await tester.pumpAndSettle();
      }

      await ask();
      expect(find.text('Delete Fall 2026?'), findsOneWidget);
      expect(find.textContaining('Its 2 courses go'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(store.removedSemesters, isEmpty);

      await ask();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(store.removedSemesters, ['fall']);
    });

    testWidgets('the header holds the bin and the plus only while it is open', (
      tester,
    ) async {
      await _pump(tester, _state(), grades: _grades());
      final statistics = tester.getCenter(find.byTooltip('Statistics'));
      final plus = tester.getCenter(find.byTooltip('Add course'));

      await tester.tap(title);
      await tester.pumpAndSettle();
      final remove = find.byTooltip('Remove semester');
      expect(tester.getCenter(remove), statistics);
      expect(tester.getCenter(find.byTooltip('Add semester')), plus);

      await tester.tapAt(const Offset(200, 780));
      await tester.pumpAndSettle();
      expect(remove, findsNothing);
      await tester.tap(find.byTooltip('Statistics'));
      await tester.pumpAndSettle();
      expect(find.byType(StatisticsScreen), findsOneWidget);
    });

    testWidgets('one plus goes around with the chooser and back', (
      tester,
    ) async {
      await _pump(tester, _state(), grades: _grades());
      double turn() => tester
          .widget<RotationTransition>(
            find.descendant(
              of: find.byTooltip('Add semester'),
              matching: find.byType(RotationTransition),
            ),
          )
          .turns
          .value;
      bool isPlusBack() => tester
          .widget<Visibility>(
            find
                .ancestor(
                  of: find.byTooltip('Add course', skipOffstage: false),
                  matching: find.byType(Visibility),
                )
                .first,
          )
          .visible;

      await tester.tap(title);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 230));
      expect(turn(), closeTo(0.5, 0.05));
      expect(isPlusBack(), isFalse);
      await tester.pumpAndSettle();
      expect(turn(), 1);

      await tester.tap(find.byTooltip('Add semester'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(200, 780));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(turn(), closeTo(0.5, 0.05));
      expect(isPlusBack(), isFalse);
      await tester.pumpAndSettle();
      expect(isPlusBack(), isTrue);
    });

    testWidgets('the form fits 320 pt with large text', (tester) async {
      await _pump(
        tester,
        _state(),
        grades: _grades(),
        language: 'kk',
        textScale: 1.3,
        size: const Size(320, 700),
      );
      await tester.tap(title);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.add).last);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('without a semester the name opens the form', (tester) async {
      await _pump(tester, _state());

      await tester.tap(find.text('Study'));
      await tester.pumpAndSettle();
      expect(find.text('${DateTime.now().year}'), findsOneWidget);
      expect(find.byTooltip('Back'), findsNothing);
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
