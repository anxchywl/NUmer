import 'package:flutter_test/flutter_test.dart';
import 'package:gradus_feature/gradus_feature.dart' as gradus;
import 'package:numer_app/core/data/grade_entities.dart';
import 'package:numer_app/core/data/grade_storage.dart';
import 'package:numer_app/core/data/local_database.dart';
import 'package:numer_app/core/data/storage.dart';
import 'package:numer_app/core/data/study_sync.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/gradus/hive_transcript_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'grades_screen_fakes.dart';
import 'gradus_fakes.dart';

CourseWork _work(
  String id, {
  double weight = 20,
  double outOf = 100,
  double? score,
}) => CourseWork(id: id, name: id, weight: weight, outOf: outOf, score: score);

void main() {
  useGradusStorage();

  late FakeGradusState state;
  late GradesStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    state = FakeGradusState()
      ..courses = [plainCourse('c1'), plainCourse('c2', credits: null)];
    await Storage.saveCourses(state.courses);
    store = GradesStore(await SharedPreferences.getInstance(), state);
  });

  tearDown(() => store.dispose());

  Future<bool> save(CourseWork work, {String course = 'c1', int? at}) =>
      store.saveWork('u1', course, work, newSemesterName: 'Fall 2026', at: at);

  LocalCourseGrade record([String id = 'c1']) =>
      GradeStorage.courseGrades().singleWhere((r) => r.id == id);

  test('the first grade makes one semester and the next ones use it', () async {
    expect(await save(_work('a', score: 91)), isTrue);
    expect(await save(_work('b')), isTrue);
    final semester = GradeStorage.semesters().single;
    expect(semester.name, 'Fall 2026');
    expect(semester.dirty, isTrue);
    expect(record().semesterId, semester.id);
    expect(record().dirty, isTrue);
    // readable at once, without the batch of the storage watch
    expect(store.overview('u1').letterOf('c1'), 'A-');
  });

  test('a first grade goes to the current semester', () async {
    await GradeStorage.putSemester(id: 's0', name: 'Spring', position: 1);
    await GradeStorage.putSemester(id: 's1', name: 'Fall', position: 2);
    await store.setCurrentSemester('u1', 's0');
    await save(_work('a'));
    expect(record().semesterId, 's0');
    expect(GradeStorage.semesters(), hasLength(2));
  });

  test('gradus reads what is written here', () async {
    await save(_work('quiz', score: 18, outOf: 20));
    await store.setLetter('u1', 'c1', 'B', newSemesterName: '');
    final read = await HiveTranscriptRepository(appState: state).load();
    final course = read.courses.single;
    final quiz = course.assignments.single;
    expect((quiz.id, quiz.weight, quiz.maximumScore), ('quiz', 20, 20));
    expect(quiz.earnedScore, 18);
    expect(course.grade!.letter, 'B');
  });

  test('what gradus writes is read and edited here', () async {
    final repository = HiveTranscriptRepository(appState: state);
    await repository.load();
    await repository.save(
      gradus.Transcript(
        semesters: [gradus.Semester(id: 's', name: 'Fall', position: 1)],
        courses: [
          gradus.Course(
            id: 'c1',
            semesterId: 's',
            title: 'c1',
            credits: 6,
            grade: gradusScale.byLetter('C'),
            assignments: [
              gradus.Assignment(
                id: 'x',
                courseId: 'c1',
                name: 'Lab',
                weight: 33.33,
                maximumScore: 10,
              ),
            ],
          ),
        ],
      ),
    );
    final lab = store.overview('u1').courseResult('c1')!.work.single;
    expect((lab.name, lab.weight, lab.score), ('Lab', 33.33, null));

    await save(_work('x', weight: 33.33, outOf: 10, score: 10));
    final read = await HiveTranscriptRepository(appState: state).load();
    expect(read.courses.single.assignments.single.earnedScore, 10);
    // the letter somebody chose in gradus is not lost on the way
    expect(read.courses.single.grade!.letter, 'C');
  });

  test(
    'weights may fill the grade exactly and not one hundredth more',
    () async {
      expect(await save(_work('a', weight: 33.34)), isTrue);
      expect(await save(_work('b', weight: 33.33)), isTrue);
      expect(await save(_work('c', weight: 33.34)), isFalse);
      expect(await save(_work('c', weight: 33.33)), isTrue);
      expect(await save(_work('d', weight: 0.01)), isFalse);
      // its own weight is free again while a piece of work is changed
      expect(await save(_work('c', weight: 33.33, score: 5)), isTrue);
      expect(record().assignments, hasLength(3));
    },
  );

  test('a refused change writes nothing', () async {
    for (final work in [
      _work('a', score: 101),
      _work('a', score: -1),
      _work('a', weight: 0),
      _work('a', outOf: 0),
      const CourseWork(id: 'a', name: ' ', weight: 10),
    ]) {
      expect(await save(work), isFalse);
    }
    expect(await save(_work('a'), course: 'c2'), isFalse);
    expect(await save(_work('a'), course: 'gone'), isFalse);
    expect(GradeStorage.courseGrades(), isEmpty);
    expect(GradeStorage.semesters(), isEmpty);
  });

  test('work gradus refuses outlives an edit beside it', () async {
    await GradeStorage.putSemester(id: 's', name: 'Fall', position: 1);
    LocalAssignment stored(String id, double weight, double score) =>
        LocalAssignment(
          id: id,
          name: id,
          weight: weight,
          maximumScore: 100,
          earnedScore: score,
        );
    await GradeStorage.putCourseGrade(
      courseId: 'c1',
      semesterId: 's',
      gradeLetter: 'Z',
      assignments: [
        stored('fine', 60, 90),
        stored('heavy', 50, 90),
        stored('broken', 10, 120),
      ],
    );
    expect(await save(_work('new', weight: 40)), isTrue);
    expect(record().assignments.map((a) => (a.id, a.weight, a.earnedScore)), [
      ('fine', 60, 90),
      ('new', 40, null),
      ('heavy', 50, 90),
      ('broken', 10, 120),
    ]);
    expect(record().gradeLetter, 'Z');
  });

  test('deleted work comes back where it was', () async {
    for (final id in ['a', 'b', 'c']) {
      await save(_work(id));
    }
    expect(await store.deleteWork('u1', 'c1', 'b'), isTrue);
    expect(record().assignments.map((a) => a.id), ['a', 'c']);
    expect(await store.deleteWork('u1', 'c1', 'b'), isFalse);
    expect(await save(_work('b'), at: 1), isTrue);
    expect(record().assignments.map((a) => a.id), ['a', 'b', 'c']);
  });

  test('a final letter can be chosen and taken away', () async {
    Future<bool> set(String? letter) =>
        store.setLetter('u1', 'c1', letter, newSemesterName: 'Fall');
    expect(await set('W'), isTrue);
    final result = store.overview('u1').courseResult('c1')!;
    expect((result.letter, result.isChosen, result.points), ('W', true, null));
    expect(await set('Z'), isFalse);
    expect(store.overview('u1').letterOf('c1'), 'W');
    expect(await set(null), isTrue);
    expect(store.overview('u1').letterOf('c1'), isNull);
  });

  test('a course moves to a semester that exists', () async {
    await GradeStorage.putSemester(id: 's0', name: 'Spring', position: 1);
    await GradeStorage.putSemester(id: 's1', name: 'Fall', position: 2);
    expect(await store.putInSemester('u1', 'c1', 's0'), isTrue);
    expect(await store.putInSemester('u1', 'c1', 'gone'), isFalse);
    expect(record().semesterId, 's0');
    // the newest semester has no course yet, so this one is current
    expect(store.overview('u1').current!.id, 's0');
    expect(store.overview('u1').courseIdsOutsideCurrentSemester, isEmpty);
    await store.setCurrentSemester('u1', 's1');
    expect(store.overview('u1').courseIdsOutsideCurrentSemester, {'c1'});
  });

  group('a record whose semester is not usable', () {
    List<(String, double, double?)> workOf(LocalCourseGrade record) => [
      for (final a in record.assignments) (a.id, a.weight, a.earnedScore),
    ];

    Future<void> pullGrade(String semesterId) => applyRemoteCourseGrade(
      LocalDatabase.instance,
      uid: 'u1',
      id: 'c1',
      data: {
        'semesterId': semesterId,
        'gradeLetter': 'W',
        'assignments': [
          {
            'id': 'old',
            'name': 'Old',
            'weight': 30,
            'maximumScore': 100,
            'earnedScore': 88,
          },
        ],
        'updatedAt': 1000,
      },
    );

    Future<void> pullSemester(String id, {bool deleted = false}) =>
        applyRemoteSemester(
          LocalDatabase.instance,
          uid: 'u1',
          id: id,
          data: {
            'name': id,
            'position': 1,
            'deleted': deleted,
            'updatedAt': 900,
          },
        );

    for (final hasOther in [true, false]) {
      test('waits for an unknown one, other semester: $hasOther', () async {
        if (hasOther) await pullSemester('other');
        final semesters = GradeStorage.semesters().length;
        await pullGrade('coming');
        expect(store.awaitsSemester('u1', 'c1'), isTrue);

        expect(await save(_work('new')), isFalse);
        expect(
          await store.setLetter('u1', 'c1', 'A', newSemesterName: 'Fall'),
          isFalse,
        );
        expect(await store.deleteWork('u1', 'c1', 'old'), isFalse);
        expect(record().semesterId, 'coming');
        expect(record().gradeLetter, 'W');
        expect(record().dirty, isFalse);
        expect(workOf(record()), [('old', 30, 88)]);
        expect(GradeStorage.semesters(), hasLength(semesters));

        await pullSemester('coming');
        expect(store.awaitsSemester('u1', 'c1'), isFalse);
        expect(await save(_work('new')), isTrue);
        expect(record().semesterId, 'coming');
        expect(workOf(record()), [('old', 30, 88), ('new', 20, null)]);
      });
    }

    for (final (name, id) in [('deleted', 'gone'), ('empty', '')]) {
      test('leaves a $name one for the current semester', () async {
        await pullSemester('now');
        if (id.isNotEmpty) await pullSemester(id, deleted: true);
        await pullGrade(id);
        expect(store.awaitsSemester('u1', 'c1'), isFalse);
        expect(await save(_work('new')), isTrue);
        expect(record().semesterId, 'now');
        expect(record().gradeLetter, 'W');
        expect(workOf(record()), [('old', 30, 88), ('new', 20, null)]);
        expect(GradeStorage.semesters().single.id, 'now');
      });

      test('leaves a $name one for a new first semester', () async {
        if (id.isNotEmpty) await pullSemester(id, deleted: true);
        await pullGrade(id);
        expect(await save(_work('new')), isTrue);
        expect(record().semesterId, GradeStorage.semesters().single.id);
        expect(workOf(record()), [('old', 30, 88), ('new', 20, null)]);
      });
    }
  });

  test('nothing is written for an account that is not open', () async {
    await save(_work('a'));
    await Storage.closeForSignOut();
    await Storage.configureForUser('u2');
    await Storage.saveCourses([plainCourse('c1')]);
    addTearDown(() => Storage.eraseUser('u2'));

    expect(await save(_work('b')), isFalse);
    expect(await store.deleteWork('u1', 'c1', 'a'), isFalse);
    await store.setTarget('u1', 3);
    await store.setCurrentSemester('u1', 's');
    expect(GradeStorage.courseGrades(), isEmpty);
    expect(store.target('u1'), isNull);

    await Storage.closeForSignOut();
    await Storage.configureForUser('u1');
    expect(record().assignments.single.id, 'a');
  });
}
