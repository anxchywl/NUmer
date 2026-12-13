import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradus_feature/gradus_feature.dart' as gradus;
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

// keeps a transcript in memory and answers the way the store does
class FakeGrades extends ChangeNotifier implements GradesStore {
  FakeGrades(this.transcript);

  gradus.Transcript transcript;
  final placed = <String, String>{};
  final halves = <String, CourseHalf>{};

  @override
  GradesOverview overview(String uid) => GradesOverview.of(
    transcript,
    semesterIds: placed,
    colors: const {'Calculus II': 0xFF3B82F6, 'General Physics I': 0xFFF59E0B},
  );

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

  final moved = <String, String>{};

  @override
  Future<void> moveCourse(
    String uid,
    String courseId,
    String semesterId,
  ) async {
    moved[courseId] = semesterId;
    transcript = transcript.copyWith(
      courses: [
        for (final course in transcript.courses)
          course.id == courseId
              ? course.copyWith(semesterId: semesterId)
              : course,
      ],
    );
    notifyListeners();
  }

  final removedSemesters = <String>[];

  @override
  Future<void> removeSemester(String uid, String semesterId) async =>
      removedSemesters.add(semesterId);

  GradeSaved answer = GradeSaved.done;

  @override
  CourseHalf? half(String uid, String courseId) => halves[courseId];

  @override
  Future<void> setHalf(String uid, String courseId, CourseHalf half) async =>
      halves[courseId] = half;

  final savedWork = <({List<WorkItem> put, Set<String> remove})>[];

  @override
  Future<GradeSaved> saveWork(
    String uid,
    String courseId, {
    List<WorkItem> put = const [],
    Set<String> remove = const {},
    required String newSemesterName,
  }) async {
    if (answer != GradeSaved.done) return answer;
    savedWork.add((put: put, remove: remove));
    transcript = gradus.Transcript(
      semesters: transcript.semesters,
      courses: [
        for (final course in transcript.courses)
          if (course.id == courseId) _changed(course, put, remove) else course,
      ],
    );
    notifyListeners();
    return answer;
  }

  gradus.Course _changed(
    gradus.Course course,
    List<WorkItem> put,
    Set<String> remove,
  ) {
    final changes = {
      for (final item in put)
        item.id: gradus.Assignment(
          id: item.id,
          courseId: course.id,
          name: item.name,
          weight: item.weight,
          maximumScore: item.maximum,
          earnedScore: item.score,
        ),
    };
    return gradus.Course(
      id: course.id,
      semesterId: course.semesterId,
      title: course.title,
      credits: course.credits,
      grade: course.grade,
      assignments: [
        for (final old in course.assignments)
          if (!remove.contains(old.id)) changes.remove(old.id) ?? old,
        ...changes.values,
      ],
    );
  }

  @override
  Future<GradeSaved> setLetter(
    String uid,
    String courseId,
    String? letter, {
    required String newSemesterName,
  }) async {
    if (answer != GradeSaved.done) return answer;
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

// answers with a list, a problem, or waits for the test
class FakeSyllabus implements SyllabusReader {
  FakeSyllabus({this.isAvailable = true});

  @override
  final bool isAvailable;

  int reads = 0;
  Future<List<WorkItem>?> Function() answer = () async => null;

  @override
  Future<List<WorkItem>?> read(String uid) {
    reads++;
    return answer();
  }
}

FakeGrades noGrades() =>
    FakeGrades(gradus.Transcript(semesters: const [], courses: const []));

// the first course is studied now, the other one was a semester ago
FakeGrades twoSemesters(String current, String earlier) => FakeGrades(
  gradus.Transcript(
    semesters: [
      gradus.Semester(id: 'fall', name: 'Fall', position: 2),
      gradus.Semester(id: 'spring', name: 'Spring', position: 1),
    ],
    courses: [
      gradedCourse(current),
      gradedCourse(earlier, semester: 'spring'),
    ],
  ),
);

// what a widget needs to know which courses are completed
List<SingleChildWidget> gradeProviders({
  GradesStore? grades,
  bool hasGpa = true,
  FakeSyllabus? syllabus,
}) => [
  Provider<SyllabusReader>.value(
    value: syllabus ?? FakeSyllabus(isAvailable: false),
  ),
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
