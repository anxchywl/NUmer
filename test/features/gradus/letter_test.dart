import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/entities/grade_entities.dart';
import 'package:numer_app/core/data/storage/grade_storage.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/core/data/sync/study_sync.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'gradus_fakes.dart';

Course _course(String id, {double? credits = 6}) => Course(
  id: id,
  name: id,
  day: '',
  start: '',
  end: '',
  colorValue: 0,
  credits: credits,
);

LocalAssignment _work(double score) => LocalAssignment(
  id: 'quiz',
  name: 'Quiz',
  weight: 100,
  maximumScore: 100,
  earnedScore: score,
);

class _Courses extends FakeGradusState {
  final removed = <String>[];

  @override
  Future<void> removeCourse(String id) async {
    removed.add(id);
    courses = [
      for (final course in courses)
        if (course.id != id) course,
    ];
    await Storage.deleteCourse(id);
  }
}

void main() {
  useGradusStorage();

  late GradesStore store;
  late _Courses state;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    state = _Courses()..courses = [_course('c1'), _course('c2', credits: null)];
    await Storage.saveCourses(state.courses);
    store = GradesStore(await SharedPreferences.getInstance(), state);
  });

  tearDown(() => store.dispose());

  Future<GradeSaved> set(
    String? letter, {
    String course = 'c1',
    String uid = 'u1',
  }) => store.setLetter(uid, course, letter, newSemesterName: 'Fall 2026');

  CourseResult? result() => store.overview('u1').courseResult('c1');

  test('a letter completes the course, without one it is open again', () async {
    expect(await set('A-'), GradeSaved.done);
    expect(GradeStorage.semesters().single.name, 'Fall 2026');
    expect(GradeStorage.courseGrades().single.dirty, isTrue);
    expect((result()!.letter, result()!.isCompleted), ('A-', true));
    expect(store.overview('u1').completedCourseIds, {'c1'});

    expect(await set(null), GradeSaved.done);
    expect(result()!.isCompleted, isFalse);
    expect(store.overview('u1').completedCourseIds, isEmpty);
  });

  test('an incomplete grade leaves the course open', () async {
    await set('I');
    expect(result()!.isCompleted, isFalse);
    await set('P');
    expect(result()!.isCompleted, isTrue);
  });

  test('marked work stays when the letter goes', () async {
    await GradeStorage.putSemester(id: 's', name: 'Fall', position: 1);
    await GradeStorage.putCourseGrade(
      courseId: 'c1',
      semesterId: 's',
      gradeLetter: null,
      assignments: [_work(91)],
    );
    await Future<void>.delayed(const Duration(milliseconds: 120));
    expect(result()!.hasMarks, isTrue);

    await set('A-');
    await set(null);
    expect(GradeStorage.courseGrades().single.assignments, hasLength(1));
  });

  test('what cannot be graded is refused', () async {
    expect(await set('A', course: 'c2'), GradeSaved.failed);
    expect(await set('A', course: 'gone'), GradeSaved.failed);
    expect(await set('A', uid: 'u2'), GradeSaved.failed);
    expect(GradeStorage.courseGrades(), isEmpty);
  });

  test('a semester that has not arrived yet is not replaced', () async {
    await GradeStorage.putCourseGrade(
      courseId: 'c1',
      semesterId: 'elsewhere',
      gradeLetter: 'B',
      assignments: const [],
    );
    expect(await set('A'), GradeSaved.stillSyncing);
    expect(GradeStorage.courseGrades().single.gradeLetter, 'B');
  });

  test('a prepared semester of today takes the letter', () async {
    await GradeStorage.putSemester(id: 'old', name: 'Spring', position: 1);
    await GradeStorage.putCourseGrade(
      courseId: 'gone',
      semesterId: 'old',
      gradeLetter: 'B',
      assignments: const [],
    );
    await GradeStorage.putSemester(id: 'new', name: ' fall 2026', position: 2);
    await set('A');
    expect(
      GradeStorage.courseGrades().singleWhere((g) => g.id == 'c1').semesterId,
      'new',
    );
  });

  test('a semester named in another language is the same one', () async {
    await GradeStorage.putSemester(
      id: 'осень',
      name: 'Осень 2026',
      position: 2,
    );
    await set('A');
    expect(GradeStorage.courseGrades().single.semesterId, 'осень');
    expect(GradeStorage.semesters(), hasLength(1));
  });

  test('a new semester leaves the courses where they are', () async {
    await set('A');
    final first = store.overview('u1').current!.id;
    final id = await store.addSemester(
      'u1',
      const Term(2027, Season.spring),
      'Spring 2027',
    );
    final grades = store.overview('u1');
    expect(grades.current!.id, first);
    expect(grades.semesters.first.id, id);
    // c2 had no record, without credits it counts as well
    expect(grades.isIn(first, 'c2'), isTrue);

    await store.placeCourse('u1', 'c2', id!);
    expect(store.overview('u1').isIn(first, 'c2'), isTrue);
  });

  test('a moved course takes its grades along and no other one', () async {
    await set('A');
    final fall = store.overview('u1').current!.id;
    final work = [const WorkItem(id: 'q', name: 'Quiz', weight: 40, score: 60)];
    await store.saveWork('u1', 'c1', put: work, newSemesterName: 'Fall 2026');
    await GradeStorage.putSemester(id: 'old', name: 'Fall 2025', position: 0);
    await Future<void>.delayed(const Duration(milliseconds: 120));

    await store.moveCourse('u1', 'c1', 'old');
    var grades = store.overview('u1');
    expect(grades.isIn('old', 'c1'), isTrue);
    expect((result()!.letter, result()!.isChosen), ('A', true));
    expect(result()!.work, work);
    // c2 had no record and would follow the current semester
    expect(grades.isIn(fall, 'c2'), isTrue);

    await store.moveCourse('u1', 'c2', 'old');
    await store.moveCourse('u1', 'c1', 'gone');
    grades = store.overview('u1');
    expect(grades.semesterIds, {'c1': 'old', 'c2': 'old'});
  });

  test('a removed semester takes only its own courses', () async {
    await set('A');
    final first = store.overview('u1').current!.id;
    final id = await store.addSemester(
      'u1',
      const Term(2027, Season.spring),
      'Spring 2027',
    );
    await store.removeSemester('u1', id!);
    expect(store.overview('u1').semesters.single.id, first);
    expect(state.removed, isEmpty);

    await store.removeSemester('u1', first);
    expect(store.overview('u1').semesters, isEmpty);
    expect(state.removed, ['c1', 'c2']);
  });

  group('a letter given before the grades arrived', () {
    final remote = {
      'semesterId': 'fall',
      'gradeLetter': null,
      'assignments': [
        {
          'id': 'quiz',
          'name': 'Quiz',
          'weight': 20,
          'maximumScore': 100,
          'earnedScore': 91,
        },
      ],
      'deleted': false,
      'updatedAt': 5,
    };
    final db = LocalDatabase.instance;
    Future<void> arrive() =>
        applyRemoteCourseGrade(db, uid: 'u1', id: 'c1', data: remote);

    test('is sent without wiping the marked work of the server', () async {
      await set('A');
      final sent = courseGradeToRemote(db.getCourseGradeById('c1')!);
      expect(sent['gradeLetter'], 'A');
      expect(sent.containsKey('assignments'), isFalse);
    });

    test('takes the marked work over and keeps the letter', () async {
      await set('A');
      await arrive();
      final record = db.getCourseGradeById('c1')!;
      expect(record.gradeLetter, 'A');
      expect(record.semesterId, 'fall');
      expect(record.assignments.single.earnedScore, 91);
      expect(record.dirty, isTrue);
      // known from here on, so removing the work is sent
      record.assignments = [];
      expect(courseGradeToRemote(record)['assignments'], isEmpty);
    });
  });

  test('no letter without a record writes nothing', () async {
    expect(await set(null), GradeSaved.done);
    expect(GradeStorage.courseGrades(), isEmpty);
  });
}
