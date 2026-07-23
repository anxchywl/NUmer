import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradus_feature/gradus_feature.dart' as gradus;
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'gradus_fakes.dart';

// keeps a transcript in memory and answers the way the store does
class FakeGrades extends ChangeNotifier implements GradesStore {
  FakeGrades(this.transcript, {this.goal});

  gradus.Transcript transcript;
  double? goal;
  String? chosen;
  bool refuses = false;
  bool isAwaiting = false;
  final saved = <(String, CourseWork, int?)>[];
  final letters = <(String, String?)>[];
  final semesterChoices = <String?>[];

  @override
  GradesOverview overview(String uid) => GradesOverview.of(
    transcript,
    chosenSemesterId: chosen,
    target: goal,
    colors: const {'Calculus II': 0xFF3B82F6, 'General Physics I': 0xFFF59E0B},
  );

  @override
  bool awaitsSemester(String uid, String courseId) => isAwaiting;

  @override
  double? target(String uid) => goal;

  @override
  Future<void> setTarget(String uid, double? target) async {
    goal = target;
    notifyListeners();
  }

  @override
  Future<void> setCurrentSemester(String uid, String? semesterId) async {
    semesterChoices.add(semesterId);
    chosen = semesterId;
    notifyListeners();
  }

  @override
  Future<bool> saveWork(
    String uid,
    String courseId,
    CourseWork work, {
    required String newSemesterName,
    int? at,
  }) async {
    if (refuses) return false;
    saved.add((courseId, work, at));
    return true;
  }

  @override
  Future<bool> deleteWork(String uid, String courseId, String workId) async {
    transcript = transcript.copyWith(
      courses: [
        for (final course in transcript.courses)
          if (course.id == courseId)
            course.copyWith(
              assignments: [
                for (final work in course.assignments)
                  if (work.id != workId) work,
              ],
            )
          else
            course,
      ],
    );
    notifyListeners();
    return true;
  }

  @override
  Future<bool> setLetter(
    String uid,
    String courseId,
    String? letter, {
    required String newSemesterName,
  }) async {
    if (refuses) return false;
    letters.add((courseId, letter));
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

gradus.Course gradedCourse(
  String name, {
  String semester = 'fall',
  double credits = 6,
  String? letter,
  List<(String, double, double?)> work = const [],
  double outOf = 100,
}) => gradus.Course(
  id: name,
  semesterId: semester,
  title: name,
  credits: credits,
  grade: letter == null ? null : gradusScale.byLetter(letter),
  assignments: [
    for (final (title, weight, score) in work)
      gradus.Assignment(
        id: title,
        courseId: name,
        name: title,
        weight: weight,
        maximumScore: outOf,
        earnedScore: score,
      ),
  ],
);

const calculusWork = <(String, double, double?)>[
  ('Quizzes', 20, 96),
  ('Homework', 10, 98),
  ('Midterm 1', 20, 92),
  ('Midterm 2', 20, 90),
  ('Final', 30, null),
];

gradus.Transcript boardTranscript() => gradus.Transcript(
  semesters: [
    gradus.Semester(id: 'spring', name: 'Spring 2026', position: 1),
    gradus.Semester(id: 'fall', name: 'Fall 2026', position: 2),
  ],
  courses: [
    gradedCourse('Calculus II', work: calculusWork),
    gradedCourse(
      'General Physics I',
      work: [('Labs', 20, 94), ('Homework', 10, 90), ('Midterm 1', 20, 82)],
    ),
    gradedCourse('Programming Principles', letter: 'B+'),
    gradedCourse('History of Kazakhstan', credits: 4),
    gradedCourse('Calculus I', semester: 'spring', letter: 'B+'),
    gradedCourse('Sport', semester: 'spring', letter: 'P', credits: 2),
  ],
);

Course plainCourse(String id, {double? credits = 6}) => Course(
  id: id,
  name: id,
  day: '',
  start: '',
  end: '',
  colorValue: 0xFF3B82F6,
  credits: credits,
);

Future<void> pumpGrades(
  WidgetTester tester,
  FakeGrades grades,
  Widget child, {
  String language = 'en',
  Brightness brightness = Brightness.light,
  double textScale = 1,
  Size size = const Size(390, 844),
}) async {
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = size * 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<GradesStore>.value(value: grades),
        ChangeNotifierProvider<AuthController>(
          create: (_) => FakeAuthController(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: NumerTheme.build(
          seed: const Color.fromARGB(255, 68, 138, 255),
          brightness: brightness,
        ).copyWith(platform: TargetPlatform.android),
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: child,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

// the course page pads its sections, so the tests do too
Widget sectionOf(Course course, {VoidCallback? onSetCredits}) => Scaffold(
  body: SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: CourseGradesSection(course: course, onSetCredits: onSetCredits),
    ),
  ),
);
