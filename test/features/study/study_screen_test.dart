import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/entities.dart';
import 'package:numer_app/core/data/storage.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/history/history.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:numer_app/features/stats/stats.dart';
import 'package:numer_app/features/study/course_page.dart';
import 'package:numer_app/features/study/study.dart';
import 'package:numer_app/features/study/study_tiles.dart';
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

LocalHabit _habit({bool archived = false}) => LocalHabit(
  id: 'h1',
  uid: 'u1',
  updatedAtMs: 1,
  name: 'read',
  colorValue: 0,
  iconCodePoint: 0,
  category: 'study',
  typeIndex: 0,
  targetValue: 1,
  comparatorIndex: 0,
  frequencyTypeIndex: 0,
  weekDays: const [],
  intervalDays: 1,
  startDateMs: 1,
  createdAtMs: 1,
  currentStreak: 0,
  longestStreak: 0,
  totalCompletions: 0,
  last7Json: '[]',
  connectedCourseIds: const [],
  sortOrder: 0,
  archived: archived,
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
    expect(find.byType(GpaTile), findsNothing);
    expect(find.byType(WeekTile), findsNothing);
  });

  testWidgets('without courses old sessions keep statistics open', (
    tester,
  ) async {
    await addStudy(tester, 'gone', daysAgo(3));
    await _pump(tester, StudyState(courses: []));

    expect(find.text('No courses yet'), findsOneWidget);
    expect(find.byType(NumerRow), findsNothing);
    await tester.tap(find.text('Statistics'));
    await tester.pumpAndSettle();
    expect(find.byType(StatsScreen), findsOneWidget);
  });

  testWidgets('without courses a first habit brings statistics', (
    tester,
  ) async {
    await _pump(tester, StudyState(courses: []));
    expect(find.text('Statistics'), findsNothing);

    await tester.runAsync(() => Storage.putHabit(_habit(archived: true)));
    await tester.pumpAndSettle();
    expect(find.text('Statistics'), findsNothing);

    await tester.runAsync(() => Storage.putHabit(_habit()));
    await tester.pumpAndSettle();
    expect(find.text('Statistics'), findsOneWidget);
  });

  testWidgets('see all is touched at 48', (tester) async {
    await _pump(tester, _state());

    expect(
      tester
          .getSize(
            find.ancestor(
              of: find.text('See all'),
              matching: find.byType(NumerPressable),
            ),
          )
          .height,
      48,
    );
  });

  testWidgets('nothing is said while the courses still load', (tester) async {
    await _pump(tester, StudyState(courses: [])..isHydrated = false);

    expect(find.text('No courses yet'), findsNothing);
  });

  testWidgets('tiles, courses and the three newest sessions', (tester) async {
    for (var day = 1; day <= 4; day++) {
      await addStudy(tester, 'a', daysAgo(day));
    }
    await _pump(tester, _state(), grades: _grades());

    expect(find.text('4.00'), findsOneWidget);
    expect(find.text('Target 3.50'), findsOneWidget);
    expect(find.byType(WeekTile), findsOneWidget);
    expect(find.byType(SessionRow), findsNWidgets(3));
    // the course of an earlier semester is left out
    expect(find.text('Calculus I'), findsNothing);
    expect(find.text('Biology'), findsOneWidget);
    expect(find.byType(NumerRow), findsNothing);
  });

  testWidgets('one tile alone fills the width', (tester) async {
    await _pump(tester, _state(), grades: _grades());

    expect(find.byType(WeekTile), findsNothing);
    expect(tester.getSize(find.byType(GpaTile)).width, 390 - 36);
    expect(find.text('No sessions yet'), findsOneWidget);
  });

  testWidgets('without the gpa module no grade is left', (tester) async {
    await addStudy(tester, 'a', daysAgo(0));
    await _pump(tester, _state(), modules: const [], grades: _grades());

    expect(find.byType(GpaTile), findsNothing);
    expect(tester.getSize(find.byType(WeekTile)).width, 390 - 36);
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
    expect(find.byType(GpaTile), findsNothing);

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

    expect(find.byType(NumerRow), findsNWidgets(2));
    await tester.tap(find.text('Other'));

    expect(opened, [_other]);
  });

  testWidgets('statistics stay reachable before the first session', (
    tester,
  ) async {
    await _pump(tester, _state());

    expect(find.byType(WeekTile), findsNothing);
    expect(find.widgetWithText(NumerRow, 'Statistics'), findsOneWidget);
  });

  testWidgets('the gpa tile opens the gpa and its semesters the module', (
    tester,
  ) async {
    final opened = <ModuleDescriptor>[];
    await _pump(tester, _state(), opened: opened, grades: _grades());

    await tester.tap(find.byType(GpaTile));
    await tester.pumpAndSettle();
    final page = tester.widget<GpaScreen>(find.byType(GpaScreen));
    final context = tester.element(find.byType(GpaScreen));
    page.onEditSemesters(context);
    expect(opened, [gradusModule]);

    page.onOpenCourse(context, 'old');
    await tester.pumpAndSettle();
    expect(tester.widget<CoursePage>(find.byType(CoursePage)).course.id, 'old');
  });

  testWidgets('a course row and its session open the course', (tester) async {
    await addStudy(tester, 'b', daysAgo(1));
    await _pump(tester, _state(), grades: _grades());

    for (final row in [find.text('Biology').first, find.byType(SessionRow)]) {
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(tester.widget<CoursePage>(find.byType(CoursePage)).course.id, 'b');
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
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

    expect(tester.widget<CoursePage>(find.byType(CoursePage)).course.id, 'b');
  });

  testWidgets('the rows at the bottom start where the rest does', (
    tester,
  ) async {
    await _pump(tester, _state(), grades: noGrades());

    final edge = tester.getTopLeft(find.text('History')).dx;
    expect(edge, 18);
    for (final title in ['Statistics', 'GPA']) {
      expect(tester.getTopLeft(find.text(title)).dx, edge, reason: title);
    }
  });

  testWidgets('the pushed pages have their title by the arrow', (tester) async {
    await _pump(tester, _state(), grades: noGrades());
    for (final (row, title) in [
      ('Statistics', 'Statistics'),
      ('GPA', 'GPA'),
      ('See all', 'History'),
    ]) {
      await tester.tap(find.text(row));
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

  testWidgets('see all opens the history', (tester) async {
    await _pump(tester, _state());

    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();

    expect(find.byType(HistoryScreen), findsOneWidget);
  });

  testWidgets('the header adds a course', (tester) async {
    await _pump(tester, _state());

    await tester.tap(find.byTooltip('Add course'));
    await tester.pumpAndSettle();

    expect(find.byType(AddCourseSheet), findsOneWidget);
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
