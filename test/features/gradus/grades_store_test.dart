import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/grade_storage.dart';
import 'package:numer_app/core/data/storage.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'gradus_fakes.dart';

const _settle = Duration(milliseconds: 120);

Course _course(String id, {double? credits = 6}) => Course(
  id: id,
  name: id,
  day: '',
  start: '',
  end: '',
  colorValue: 0,
  credits: credits,
);

Future<void> _grade(String course, String letter, {String semester = 's1'}) =>
    GradeStorage.putCourseGrade(
      courseId: course,
      semesterId: semester,
      gradeLetter: letter,
      assignments: const [],
    );

void main() {
  useGradusStorage();

  late FakeGradusState state;
  late SharedPreferences prefs;
  late GradesStore store;
  var changes = 0;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    state = FakeGradusState()..courses = [_course('c1'), _course('c2')];
    await GradeStorage.putSemester(id: 's1', name: 'Fall', position: 2);
    await GradeStorage.putSemester(id: 's0', name: 'Spring', position: 1);
    await _grade('c1', 'A');
    store = GradesStore(prefs, state);
    changes = 0;
    store.addListener(() => changes++);
  });

  tearDown(() => store.dispose());

  test('an edit in storage refreshes once per batch', () async {
    expect(store.overview('u1').current!.gpa, 4);
    await _grade('c2', 'C');
    await _grade('c1', 'B');
    await Future<void>.delayed(_settle);
    expect(changes, 1);
    expect(store.overview('u1').current!.gpa, 2.5);
  });

  test('a course that changes in place is noticed, a tick is not', () async {
    store.overview('u1');
    await _grade('c2', 'C');
    await Future<void>.delayed(_settle);
    changes = 0;
    state.notifyListeners();
    expect(changes, 0);

    state.courses[1] = _course('c2', credits: 12);
    state.notifyListeners();
    expect(changes, 1);
    expect(store.overview('u1').current!.gpa, closeTo(8 / 3, 1e-9));
  });

  test('the target is kept per account and can be cleared', () async {
    store.overview('u1');
    await store.setTarget('u1', 3.5);
    expect(changes, 1);
    expect(store.overview('u1').target, 3.5);
    expect(store.target('u2'), isNull);
    expect(GradesStore(prefs, state).target('u1'), 3.5);

    await store.setTarget('u1', null);
    expect(store.overview('u1').target, isNull);
    await expectLater(store.setTarget('u1', 4.5), throwsArgumentError);
  });

  test('a deleted chosen semester falls back to the newest', () async {
    store.overview('u1');
    await store.setCurrentSemester('u1', 's0');
    expect(store.overview('u1').current!.id, 's0');
    await GradeStorage.deleteSemester('s0');
    await Future<void>.delayed(_settle);
    expect(store.overview('u1').current!.id, 's1');
  });

  test('another account sees nothing until its storage opens', () async {
    store.overview('u1');
    expect(store.overview('u2'), GradesOverview.empty);

    await Storage.closeForSignOut();
    await Future<void>.delayed(Duration.zero);
    expect(store.overview('u1'), GradesOverview.empty);

    await Storage.configureForUser('u1');
    state.notifyListeners();
    expect(changes, 1);
    expect(store.overview('u1').current!.gpa, 4);
    await _grade('c1', 'B');
    await Future<void>.delayed(_settle);
    expect(store.overview('u1').current!.gpa, 3);
  });
}
