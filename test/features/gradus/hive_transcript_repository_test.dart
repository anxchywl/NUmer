import 'package:flutter_test/flutter_test.dart';
import 'package:gradus_feature/gradus_feature.dart' as gradus;
import 'package:numer_app/core/data/grade_entities.dart';
import 'package:numer_app/core/data/grade_storage.dart';
import 'package:numer_app/core/data/local_database.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/hive_transcript_repository.dart';

import 'gradus_fakes.dart';

const _scale = gradus.FourPointScale();

gradus.Course _course({
  String title = 'Algebra',
  double credits = 6,
  String code = 'MATH 101',
  String? letter = 'A',
  List<gradus.Assignment> assignments = const [],
}) => gradus.Course(
  id: 'c1',
  semesterId: 's1',
  title: title,
  credits: credits,
  code: code,
  grade: letter == null ? null : _scale.byLetter(letter),
  assignments: assignments,
);

gradus.Assignment _assignment({double weight = 40, double? earned}) =>
    gradus.Assignment(
      id: 'a1',
      courseId: 'c1',
      name: 'Midterm',
      weight: weight,
      maximumScore: 100,
      earnedScore: earned,
    );

LocalAssignment _stored(String id, double weight) =>
    LocalAssignment(id: id, name: id, weight: weight, maximumScore: 10);

// reduced to plain values, since the domain types have no equality
List<Object?> _snapshot(Iterable<gradus.Semester> s, List<gradus.Course> c) => [
  for (final x in [...s]..sort((a, b) => a.id.compareTo(b.id)))
    '${x.id}|${x.name}|${x.position}',
  for (final x in [...c]..sort((a, b) => a.id.compareTo(b.id))) ...[
    '${x.id}|${x.semesterId}|${x.title}|${x.credits}|${x.code}|'
        '${x.grade?.letter}',
    for (final a in x.assignments)
      '${a.id}|${a.courseId}|${a.name}|${a.weight}|${a.maximumScore}|'
          '${a.earnedScore}',
  ],
];

void main() {
  useGradusStorage();

  late FakeGradusState state;
  late HiveTranscriptRepository repository;

  setUp(() {
    state = FakeGradusState();
    repository = HiveTranscriptRepository(appState: state);
  });

  Future<dynamic> open() async {
    final controller = gradus.GradusDependencies(
      transcript: repository,
      scales: const gradus.StaticGradeScaleRepository(),
    ).createController();
    addTearDown(controller.dispose);
    await controller.load();
    return controller;
  }

  Future<dynamic> openWithCourse() async {
    final controller = await open();
    await controller.addSemester(gradus.Semester(id: 's1', name: 'Fall'));
    await controller.addCourse(_course());
    return controller;
  }

  Future<void> expectStored(dynamic controller) async {
    expect(controller.failure, isNull);
    final loaded = await HiveTranscriptRepository(appState: state).load();
    expect(
      _snapshot(loaded.semesters, loaded.courses),
      _snapshot(
        controller.semesters as List<gradus.Semester>,
        controller.allCourses as List<gradus.Course>,
      ),
    );
  }

  group('each edit is stored', () {
    test('add semester', () async {
      final controller = await open();

      await controller.addSemester(gradus.Semester(id: 's1', name: 'Fall'));

      await expectStored(controller);
      expect(GradeStorage.semesters().single.name, 'Fall');
    });

    test('rename semester', () async {
      final controller = await openWithCourse();

      await controller.updateSemester(
        gradus.Semester(id: 's1', name: 'Autumn'),
      );

      await expectStored(controller);
      expect(GradeStorage.semesters().single.name, 'Autumn');
    });

    test('remove an empty semester', () async {
      final controller = await open();
      await controller.addSemester(gradus.Semester(id: 's1', name: 'Fall'));

      await controller.removeSemester('s1');

      await expectStored(controller);
      expect(GradeStorage.semesters(), isEmpty);
    });

    test('add course', () async {
      final controller = await openWithCourse();

      await expectStored(controller);
      final course = state.courses.single;
      expect([course.day, course.start, course.end], ['', '', '']);
      expect(course.colorValue, 0xFF3B82F6);
      expect(course.hiddenFromLeaderboard, isTrue);
      expect(GradeStorage.courseCode('c1'), 'MATH 101');
    });

    test('edit course title, credits, code and letter', () async {
      final controller = await openWithCourse();

      await controller.updateCourse(
        _course(title: 'Calculus', credits: 8, code: 'MATH 162', letter: 'B+'),
      );

      await expectStored(controller);
      expect(state.updated.single.name, 'Calculus');
      expect(state.updated.single.credits, 8);
      expect(GradeStorage.courseCode('c1'), 'MATH 162');
      expect(GradeStorage.courseGrades().single.gradeLetter, 'B+');
    });

    test('a letter change leaves the course record alone', () async {
      final controller = await openWithCourse();

      await controller.updateCourse(_course(letter: 'C'));

      await expectStored(controller);
      expect(state.updated, isEmpty);
    });

    test('remove course keeps the numer course', () async {
      final controller = await openWithCourse();

      await controller.removeCourse('c1');

      await expectStored(controller);
      expect(GradeStorage.courseGrades(), isEmpty);
      expect(LocalDatabase.instance.getCourseGradeById('c1')!.deleted, isTrue);
      expect(state.courses.single.id, 'c1');
    });

    test('add assignment', () async {
      final controller = await openWithCourse();

      await controller.addAssignment(_assignment());

      await expectStored(controller);
      expect(GradeStorage.courseGrades().single.assignments.single.id, 'a1');
    });

    test('edit assignment', () async {
      final controller = await openWithCourse();
      await controller.addAssignment(_assignment());

      await controller.updateAssignment(_assignment(weight: 50, earned: 90));

      await expectStored(controller);
      final stored = GradeStorage.courseGrades().single.assignments.single;
      expect([stored.weight, stored.earnedScore], [50, 90]);
    });

    test('remove assignment', () async {
      final controller = await openWithCourse();
      await controller.addAssignment(_assignment());

      await controller.removeAssignment('c1', 'a1');

      await expectStored(controller);
      expect(GradeStorage.courseGrades().single.assignments, isEmpty);
    });
  });

  group('load', () {
    Future<void> store({
      String name = 'Algebra',
      double? credits = 6,
      String semesterId = 's1',
      String? letter,
      List<LocalAssignment> assignments = const [],
    }) async {
      await GradeStorage.putSemester(id: 's1', name: 'Fall', position: 0);
      await state.addCourse(
        Course(
          id: 'c1',
          name: name,
          day: '',
          start: '',
          end: '',
          colorValue: 0,
          credits: credits,
        ),
      );
      await GradeStorage.putCourseGrade(
        courseId: 'c1',
        semesterId: semesterId,
        gradeLetter: letter,
        assignments: assignments,
      );
    }

    void expectKept() {
      expect(state.courses, hasLength(1));
      expect(GradeStorage.courseGrades(), hasLength(1));
    }

    test('an unknown letter gives no grade', () async {
      await store(letter: 'Z');

      final loaded = await repository.load();

      expect(loaded.courses.single.grade, isNull);
    });

    test('an assignment over the weight budget is dropped', () async {
      await store(
        assignments: [_stored('a', 60), _stored('b', 50), _stored('c', 30)],
      );

      final loaded = await repository.load();

      expect(loaded.courses.single.assignments.map((a) => a.id), ['a', 'c']);
    });

    test('weights that add up to exactly 100 all load', () async {
      await store(
        assignments: [
          _stored('a', 33.34),
          _stored('b', 33.33),
          _stored('c', 33.33),
        ],
      );

      final loaded = await repository.load();

      expect(loaded.courses.single.assignments, hasLength(3));
    });

    test('an invalid assignment is skipped', () async {
      await store(assignments: [_stored('a', 0), _stored('b', 10)]);

      final loaded = await repository.load();

      expect(loaded.courses.single.assignments.single.id, 'b');
    });

    test('a course without credits is left out', () async {
      await store(credits: null);

      expect((await repository.load()).courses, isEmpty);
      expectKept();
    });

    test('a course with too many credits is left out', () async {
      await store(credits: 25);

      expect((await repository.load()).courses, isEmpty);
      expectKept();
    });

    test('a course with a blank name is left out', () async {
      await store(name: '  ');

      expect((await repository.load()).courses, isEmpty);
      expectKept();
    });

    test('a course in a deleted semester is left out', () async {
      await store();
      await GradeStorage.deleteSemester('s1');

      expect((await repository.load()).courses, isEmpty);
      expectKept();
    });

    test('a numer course without a grade record is not listed', () async {
      await store();
      await GradeStorage.deleteCourseGrade('c1');

      expect((await repository.load()).courses, isEmpty);
    });
  });

  test('a failed write rolls back and the next save writes again', () async {
    final controller = await open();
    await controller.addSemester(gradus.Semester(id: 's1', name: 'Fall'));
    state.failNextAdd = true;

    await controller.addCourse(_course());

    expect(controller.allCourses, isEmpty);
    expect(controller.failure, isA<TranscriptWriteException>());
    expect(GradeStorage.courseGrades(), isEmpty);

    await controller.addCourse(_course());

    expect(state.added, hasLength(1));
    expect(state.updated.single.id, 'c1');
    expect(state.courses.single.id, 'c1');
    expect(GradeStorage.courseCode('c1'), 'MATH 101');
    expect(GradeStorage.courseGrades().single.id, 'c1');
  });
}
