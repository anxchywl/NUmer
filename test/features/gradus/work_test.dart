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

WorkItem _item(String id, double weight, {double? score}) =>
    WorkItem(id: id, name: id, weight: weight, score: score);

void main() {
  useGradusStorage();

  late GradesStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final state = FakeGradusState()
      ..courses = [_course('c1'), _course('c2', credits: null)];
    await Storage.saveCourses(state.courses);
    store = GradesStore(await SharedPreferences.getInstance(), state);
  });

  tearDown(() => store.dispose());

  Future<GradeSaved> save({
    List<WorkItem> put = const [],
    Set<String> remove = const {},
    String course = 'c1',
    String uid = 'u1',
  }) => store.saveWork(
    uid,
    course,
    put: put,
    remove: remove,
    newSemesterName: 'Fall 2026',
  );

  CourseResult result() => store.overview('u1').courseResult('c1')!;

  test('marks give the letter without completing the course', () async {
    await save(put: [_item('quiz', 40), _item('final', 60)]);
    expect(result().work.map((item) => item.id), ['quiz', 'final']);
    expect((result().letter, result().hasMarks), (null, false));

    await save(put: [_item('quiz', 40, score: 91)]);
    expect(result().work, [_item('quiz', 40, score: 91), _item('final', 60)]);
    expect(result().letter, 'A-');
    expect(result().percentage, closeTo(91, 1e-9));
    expect(result().markedWeight, 40);
    expect(result().isCompleted, isFalse);
    expect(GradeStorage.semesters().single.name, 'Fall 2026');

    await save(put: [_item('quiz', 40)]);
    expect(result().hasMarks, isFalse);
  });

  test('a score on the edge of a letter earns it at any weight', () async {
    for (var weight = 1.0; weight <= 100; weight++) {
      await save(put: [_item('quiz', weight, score: 90)]);
      expect(result().letter, 'A-', reason: '$weight');
    }
  });

  test('more than the full weight is refused and nothing changes', () async {
    await save(put: [_item('a', 60), _item('b', 40)]);
    expect(await save(put: [_item('c', 1)]), GradeSaved.failed);
    // b would fall out if a grew
    expect(await save(put: [_item('a', 61)]), GradeSaved.failed);
    expect(result().work, [_item('a', 60), _item('b', 40)]);

    expect(await save(put: [_item('a', 61)], remove: {'b'}), GradeSaved.done);
    expect(result().work, [_item('a', 61)]);
  });

  test('what could not be read back is refused', () async {
    for (final item in [
      _item('zero', 0),
      _item(' ', 10),
      _item('over', 10, score: 101),
      const WorkItem(id: 'x', name: 'x', weight: 10, maximum: 0),
    ]) {
      expect(await save(put: [item]), GradeSaved.failed, reason: item.id);
    }
    expect(GradeStorage.courseGrades(), isEmpty);
  });

  test('only a course with credits of this account takes work', () async {
    expect(await save(put: [_item('a', 1)], course: 'c2'), GradeSaved.failed);
    expect(await save(put: [_item('a', 1)], course: 'no'), GradeSaved.failed);
    expect(await save(put: [_item('a', 1)], uid: 'u2'), GradeSaved.failed);
  });

  test('the chosen letter stays when the work changes', () async {
    await store.setLetter('u1', 'c1', 'I', newSemesterName: 'Fall 2026');
    await save(put: [_item('a', 50, score: 80)]);
    expect((result().letter, result().isChosen), ('I', true));
  });

  test('work removed before the first sync is sent as removed', () async {
    await store.setLetter('u1', 'c1', 'I', newSemesterName: 'Fall 2026');
    await save(put: [_item('a', 50)]);
    await save(remove: {'a'});
    final record = LocalDatabase.instance.getCourseGradeById('c1')!;
    expect(courseGradeToRemote(record)['assignments'], isEmpty);
  });

  test(
    'the last mark gives the final grade, taking one back opens it',
    () async {
      await save(put: [_item('quiz', 40, score: 91), _item('final', 60)]);
      expect(result().isCompleted, isFalse);
      await save(put: [_item('final', 60, score: 91)]);
      expect((result().letter, result().isCompleted), ('A-', true));

      // a corrected mark takes the letter with it
      await save(put: [_item('final', 60, score: 60)]);
      expect((result().letter, result().isCompleted), ('C+', true));

      await save(put: [_item('final', 60)]);
      expect((result().isChosen, result().isCompleted), (false, false));
    },
  );

  test('marks below the full weight are not final', () async {
    await save(put: [_item('quiz', 40, score: 91)]);
    expect(result().isChosen, isFalse);
  });

  test(
    'full marks are the final grade with or without a stored letter',
    () async {
      await save(put: [_item('final', 100, score: 91)]);
      await store.setLetter('u1', 'c1', null, newSemesterName: 'Fall 2026');
      expect((result().letter, result().isCompleted), ('A-', true));
      expect(result().canLoseLetter, isFalse);
      expect(store.overview('u1').completedCourseIds, {'c1'});

      await store.setLetter('u1', 'c1', 'W', newSemesterName: 'Fall 2026');
      expect((result().letter, result().canLoseLetter), ('W', true));
      await store.setLetter('u1', 'c1', null, newSemesterName: 'Fall 2026');
      await save(put: [_item('final', 100)]);
      expect(result().isCompleted, isFalse);
    },
  );

  test('a chosen letter wins over the marks until it is removed', () async {
    Future<void> choose(String? letter) =>
        store.setLetter('u1', 'c1', letter, newSemesterName: 'Fall 2026');
    for (final (letter, gpa) in [('B', 3.0), ('A-', 3.67), ('P', null)]) {
      await save(put: [_item('quiz', 40, score: 91), _item('final', 60)]);
      await choose(letter);
      expect((result().letter, result().isCompleted), (letter, true));
      for (final score in [100.0, 20.0, null]) {
        await save(put: [_item('final', 60, score: score)]);
        expect(result().letter, letter, reason: '$letter with $score');
        expect(store.overview('u1').cgpa, gpa);
        expect(store.overview('u1').current!.gpa, gpa);
      }
      expect(result().percentage, closeTo(91, 1e-9));
      expect(result().work, hasLength(2));
      expect(result().canLoseLetter, isTrue);

      await save(put: [_item('final', 60, score: 91)]);
      await choose(null);
      expect((result().letter, result().isChosen), ('A-', false));
    }
  });

  group('a letter of an older version', () {
    Future<void> stored(String letter, List<double?> scores) async {
      await GradeStorage.putSemester(id: 's', name: 'Fall 2026', position: 1);
      await GradeStorage.putCourseGrade(
        courseId: 'c1',
        semesterId: 's',
        gradeLetter: letter,
        assignments: [
          for (final (i, score) in scores.indexed)
            LocalAssignment(
              id: '$i',
              name: '$i',
              weight: 50,
              maximumScore: 100,
              earnedScore: score,
            ),
        ],
      );
      await Future<void>.delayed(const Duration(milliseconds: 120));
    }

    test('that came from full marks still follows them', () async {
      await stored('A-', [91, 91]);
      expect((result().letter, result().isChosen), ('A-', false));
      expect(result().isCompleted, isTrue);
      await save(put: [_item('1', 50, score: 61)]);
      expect(result().letter, 'B-');
      await save(put: [_item('1', 50)]);
      expect((result().isChosen, result().isCompleted), (false, false));
    });

    test('that was picked before the marks were full stays', () async {
      await stored('B', [91, null]);
      expect((result().letter, result().isChosen), ('B', true));
      await save(put: [_item('1', 50, score: 100)]);
      expect((result().letter, result().isChosen), ('B', true));
    });

    test('that replaced the chosen one counts as its own', () async {
      await stored('A-', [91, 91]);
      LocalDatabase.instance.getCourseGradeById('c1')!.chosenLetter = 'B';
      await save(put: [_item('1', 50, score: 61)]);
      expect(result().letter, 'B-');
    });
  });

  test('thirds add up to the full weight', () {
    final work = [_item('a', 33.33), _item('b', 33.33), _item('c', 33.34)];
    expect((totalWeight(work), freeWeight(work)), (100, 0));
  });

  test('the half of a course is kept per account', () async {
    expect(store.half('u1', 'c1'), isNull);
    await store.setHalf('u1', 'c1', CourseHalf.grades);
    await store.setHalf('u1', 'gone', CourseHalf.time);
    await store.setHalf('u1', 'c2', CourseHalf.time);
    await store.setHalf('u2', 'c1', CourseHalf.time);

    expect(store.half('u1', 'c1'), CourseHalf.grades);
    expect(store.half('u1', 'c2'), CourseHalf.time);
    // a course that is not there any more is forgotten with the next one
    expect(store.half('u1', 'gone'), isNull);
    expect(store.half('u2', 'c1'), isNull);
  });
}
