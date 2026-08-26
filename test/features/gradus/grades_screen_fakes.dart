import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradus_feature/gradus_feature.dart' as gradus;
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

// keeps a transcript in memory and answers the way the store does
class FakeGrades extends ChangeNotifier implements GradesStore {
  FakeGrades(this.transcript, {this.goal});

  gradus.Transcript transcript;
  final placed = <String, String>{};
  double? goal;

  @override
  GradesOverview overview(String uid) => GradesOverview.of(
    transcript,
    target: goal,
    semesterIds: placed,
    colors: const {'Calculus II': 0xFF3B82F6, 'General Physics I': 0xFFF59E0B},
  );

  @override
  double? target(String uid) => goal;

  @override
  Future<void> setTarget(String uid, double? target) async {
    goal = target;
    notifyListeners();
  }

  @override
  Future<String?> addSemester(String uid, Term term, String name) async {
    transcript = gradus.Transcript(
      semesters: [
        ...transcript.semesters,
        gradus.Semester(id: name, name: name, position: 99),
      ],
      courses: transcript.courses,
    );
    notifyListeners();
    return name;
  }

  @override
  Future<void> placeCourse(
    String uid,
    String courseId,
    String semesterId,
  ) async {
    placed[courseId] = semesterId;
    notifyListeners();
  }

  final removedSemesters = <String>[];

  @override
  Future<void> removeSemester(String uid, String semesterId) async =>
      removedSemesters.add(semesterId);

  LetterSaved answer = LetterSaved.done;

  @override
  Future<LetterSaved> setLetter(
    String uid,
    String courseId,
    String? letter, {
    required String newSemesterName,
  }) async {
    if (answer != LetterSaved.done) return answer;
    transcript = gradus.Transcript(
      semesters: transcript.semesters,
      courses: [
        for (final course in transcript.courses)
          if (course.id == courseId)
            gradus.Course(
              id: course.id,
              semesterId: course.semesterId,
              title: course.title,
              credits: course.credits,
              grade: letter == null ? null : gradusScale.byLetter(letter),
              assignments: course.assignments,
            )
          else
            course,
      ],
    );
    notifyListeners();
    return answer;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeGpaFlag extends ChangeNotifier implements AppConfigService {
  FakeGpaFlag(this.hasGpa);

  final bool hasGpa;

  @override
  bool isModuleVisible(String moduleId, String uid) => hasGpa;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

FakeGrades noGrades() =>
    FakeGrades(gradus.Transcript(semesters: const [], courses: const []));

// what a widget needs to know which courses are completed
List<SingleChildWidget> gradeProviders({
  GradesStore? grades,
  bool hasGpa = true,
}) => [
  ChangeNotifierProvider<GradesStore>.value(value: grades ?? noGrades()),
  ChangeNotifierProvider<AppConfigService>(create: (_) => FakeGpaFlag(hasGpa)),
];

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
