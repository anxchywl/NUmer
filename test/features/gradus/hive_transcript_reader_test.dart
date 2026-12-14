import 'package:flutter_test/flutter_test.dart';
import 'package:gradus_feature/gradus_feature.dart' as gradus;
import 'package:numer_app/core/data/entities/grade_entities.dart';
import 'package:numer_app/core/data/storage/grade_storage.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/grades_overview.dart';
import 'package:numer_app/features/gradus/hive_transcript_reader.dart';

import 'gradus_fakes.dart';

LocalAssignment _stored(String id, double weight) =>
    LocalAssignment(id: id, name: id, weight: weight, maximumScore: 10);

void main() {
  useGradusStorage();

  late FakeGradusState state;
  setUp(() => state = FakeGradusState());

  gradus.Transcript load() =>
      const HiveTranscriptReader(gradusScale).read(state.courses);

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

    final loaded = load();

    expect(loaded.courses.single.grade, isNull);
  });

  test('an assignment over the weight budget is dropped', () async {
    await store(
      assignments: [_stored('a', 60), _stored('b', 50), _stored('c', 30)],
    );

    final loaded = load();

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

    final loaded = load();

    expect(loaded.courses.single.assignments, hasLength(3));
  });

  test('an invalid assignment is skipped', () async {
    await store(assignments: [_stored('a', 0), _stored('b', 10)]);

    final loaded = load();

    expect(loaded.courses.single.assignments.single.id, 'b');
  });

  test('a course without credits is left out', () async {
    await store(credits: null);

    expect(load().courses, isEmpty);
    expectKept();
  });

  test('a course with too many credits is left out', () async {
    await store(credits: 25);

    expect(load().courses, isEmpty);
    expectKept();
  });

  test('a course with a blank name is left out', () async {
    await store(name: '  ');

    expect(load().courses, isEmpty);
    expectKept();
  });

  test('a course in a deleted semester is left out', () async {
    await store();
    await GradeStorage.deleteSemester('s1');

    expect(load().courses, isEmpty);
    expectKept();
  });

  test('a numer course without a grade record is not listed', () async {
    await store();
    await GradeStorage.deleteCourseGrade('c1');

    expect(load().courses, isEmpty);
  });
}
