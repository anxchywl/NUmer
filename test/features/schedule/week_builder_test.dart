import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/schedule/weeks/week_builder.dart';
import 'package:numer_app/features/schedule/weeks/week_solver.dart';

import 'schedule_fixture.dart';

String? sectionOf(WeekBuilder builder, String code, String kind) => builder
    .classes
    .where((one) => one.id == (code: code, kind: kind))
    .firstOrNull
    ?.section
    .id;

void main() {
  test('courses added one by one become a week that can be saved', () {
    final builder = WeekBuilder(term(), const []);
    expect(builder.canSave, isFalse);
    builder
      ..add(physics)
      ..add(algebra)
      ..add(algebra);
    expect(builder.courses, hasLength(2));
    expect(builder.courses.map((one) => one.color), [0, 1]);
    expect(builder.hasWeek, isTrue);
    expect(builder.canSave, isTrue);
    expect(builder.picks.first.sections.keys, ['L', 'Lb']);
  });

  test('a saved week opens as it is, without anything to save', () {
    final builder = WeekBuilder(term(), const [physicsPick, algebraPick]);
    expect(builder.picks, const [physicsPick, algebraPick]);
    expect(builder.canSave, isFalse);
    builder.turn(1);
    expect(builder.at, 1);
    expect(builder.canSave, isTrue);
  });

  test('a course added to a saved week leaves its classes in place', () {
    final builder = WeekBuilder(term(), const [algebraPick])..add(physics);
    expect(sectionOf(builder, 'MATH 161', 'L'), '2L');
  });

  test('a class moved by hand stays and the others give way', () {
    final builder = WeekBuilder(term(), const [algebraPick, physicsPick]);
    const lecture = (code: 'MATH 161', kind: 'L');
    builder.openPart(lecture);
    final other = builder.openSpots.single;
    builder.moveTo(other.index);
    expect(sectionOf(builder, 'MATH 161', 'L'), '1L');
    expect(sectionOf(builder, 'PHYS 161', 'Lb'), '3Lb');
    expect(builder.isKept(lecture), isTrue);
    builder.choose(WeekWay.laterStart);
    expect(sectionOf(builder, 'MATH 161', 'L'), '1L');
    builder.toggleKept(lecture);
    expect(builder.isKept(lecture), isFalse);
    expect(builder.count, 3);
  });

  test('sections at the same time can be turned through', () {
    final builder = WeekBuilder(term(), const [physicsPick])
      ..openPart((code: 'PHYS 161', kind: 'Lb'))
      ..turnSection(1);
    expect(sectionOf(builder, 'PHYS 161', 'Lb'), '2Lb');
    expect(builder.fullCount, 1);
    builder.turnSection(1);
    expect(sectionOf(builder, 'PHYS 161', 'Lb'), '1Lb');
  });

  test('says which course does not fit', () {
    final wall = course('ART 1', {
      'L': [
        section('1L', [for (var day = 1; day < 6; day++) meet(day, 480, 1200)]),
      ],
    });
    final builder = WeekBuilder(term([physics, algebra, wall]), const [])
      ..add(physics)
      ..add(algebra)
      ..add(wall);
    expect(builder.hasWeek, isFalse);
    expect(builder.canSave, isFalse);
    expect(builder.inTheWay, ['ART 1']);
    builder.remove('ART 1');
    expect(builder.hasWeek, isTrue);
  });

  test('a colour stays with its course when another goes', () {
    final builder = WeekBuilder(term(), const [physicsPick, algebraPick])
      ..remove('PHYS 161');
    expect(builder.courses.single.color, 1);
    builder.add(history);
    expect(builder.courses.last.color, 0);
  });

  test('the last course can go, which clears the saved week', () {
    final builder = WeekBuilder(term(), const [algebraPick])
      ..remove('MATH 161');
    expect(builder.canSave, isTrue);
    expect(builder.picks, isEmpty);
  });

  test('a section gone from the timetable is chosen again', () {
    final builder = WeekBuilder(term(), const [physicsPick, algebraPick])
      ..follow(
        term([
          physics,
          course('MATH 161', {
            'L': [
              section('5L', [meet(5, 540, 590)]),
            ],
          }),
        ]),
      );
    expect(sectionOf(builder, 'MATH 161', 'L'), '5L');
    expect(sectionOf(builder, 'PHYS 161', 'Lb'), '1Lb');
    expect(builder.canSave, isTrue);
  });

  test('a course gone from the timetable waits and comes back', () {
    final builder = WeekBuilder(term([algebra]), const [
      physicsPick,
      algebraPick,
    ]);
    expect(builder.gone, ['PHYS 161']);
    expect(builder.canSave, isFalse);
    expect(builder.picks, contains(physicsPick));

    builder.follow(term());
    expect(builder.gone, isEmpty);
    expect(sectionOf(builder, 'PHYS 161', 'L'), '1L');

    builder
      ..follow(term([algebra]))
      ..remove('PHYS 161');
    expect(builder.gone, isEmpty);
    expect(builder.picks, [algebraPick]);
    expect(builder.canSave, isTrue);
  });

  test('a kind of class that goes while it is open is left', () {
    final builder = WeekBuilder(term(), const [physicsPick])
      ..openPart((code: 'PHYS 161', kind: 'Lb'))
      ..follow(
        term([
          course('PHYS 161', {'L': physics.parts.first.sections}),
        ]),
      );
    expect(builder.part, isNull);
    expect(builder.openSpots, isEmpty);
    expect(builder.hasWeek, isTrue);
  });

  test('a section without numbers is not full', () {
    final some = section('1L', const [], seats: 0);
    expect(some.isFull, isFalse);
    expect(section('1L', const [], seats: 0, taken: 1).isFull, isTrue);
  });

  test('only a class with other times can be held in place', () {
    final builder = WeekBuilder(term(), const [physicsPick, algebraPick]);
    expect(builder.hasChoice((code: 'PHYS 161', kind: 'L')), isFalse);
    expect(builder.hasChoice((code: 'MATH 161', kind: 'L')), isTrue);
  });
}
