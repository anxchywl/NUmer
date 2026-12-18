import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/schedule/data/class_changes.dart';
import 'package:numer_app/features/schedule/data/class_plan.dart';
import 'package:numer_app/features/schedule/data/class_timetable.dart';

import 'schedule_fixture.dart';

final _checked = DateTime.utc(2027);
final _later = DateTime.utc(2027, 1, 2);

ClassTerm _lecture(List<ClassMeet> meets, {int taken = 0}) => term([
  course('MATH 161', {
    'L': [section('2L', meets, taken: taken)],
  }),
]);

final _known = _lecture([meet(1, 660, 710), meet(3, 660, 710)]);

// what is stored goes through its text, as on another device
List<ClassPick> _picks() => decodePicks(
  encodePicks(rememberHours(const [algebraPick], _known, _checked)),
);

List<ClassChange> _changes(ClassTerm now, {DateTime? at}) =>
    changesOf(ClassPlan(now, _picks()), now, at ?? _later);

void main() {
  test('another time or room is a change and keeps what it was', () {
    final moved = _changes(_lecture([meet(1, 720, 770), meet(3, 660, 710)]));
    expect(moved.single.planned.course.code, 'MATH 161');
    expect(moved.single.before.map((one) => one.from), [660, 660]);

    final room = _lecture([
      meet(1, 660, 710, room: '8.105'),
      meet(3, 660, 710),
    ]);
    expect(_changes(room), hasLength(1));
    expect(_changes(_lecture(const [])), hasLength(1));
  });

  test('seats and the order of the hours are no change', () {
    final same = _lecture([meet(3, 660, 710), meet(1, 660, 710)], taken: 9);
    expect(_changes(same), isEmpty);
  });

  test('an older timetable does not undo what was seen', () {
    final older = _lecture([meet(1, 720, 770)]);
    expect(_changes(older, at: DateTime.utc(2026, 12, 30)), isEmpty);
  });

  test('picks from before this and gone sections stay silent', () {
    final now = _lecture([meet(1, 720, 770)]);
    expect(
      changesOf(ClassPlan(now, const [algebraPick]), now, _later),
      isEmpty,
    );
    final gone = term([physics]);
    expect(changesOf(ClassPlan(gone, _picks()), gone, _later), isEmpty);
  });

  test('what was seen is no part of the choice', () {
    expect(_picks().single, algebraPick);
  });
}
