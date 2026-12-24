import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/schedule/weeks/week_slots.dart';
import 'package:numer_app/features/schedule/weeks/week_solver.dart';
import 'package:numer_app/features/schedule/data/class_timetable.dart';

import 'schedule_fixture.dart';

List<WeekSlot> slotsOf(List<ClassCourse> courses) => [
  for (final course in courses)
    for (final part in course.parts) WeekSlot.of(course.code, part),
];

bool overlaps(List<WeekSlot> slots, Week week) {
  for (var a = 0; a < week.length; a++) {
    for (var b = a + 1; b < week.length; b++) {
      if (spotsClash(slots[a].spots[week[a]], slots[b].spots[week[b]])) {
        return true;
      }
    }
  }
  return false;
}

int fullOf(List<WeekSlot> slots, Week week) => [
  for (final (index, spot) in week.indexed)
    if (slots[index].spots[spot].isFull) spot,
].length;

void main() {
  test('sections at the same time are one spot, a free one leads', () {
    final lab = slotsOf([physics])[1];
    expect(lab.spots.map((spot) => spot.sections.map((one) => one.id)), [
      ['1Lb', '2Lb'],
      ['3Lb'],
    ]);
    expect(lab.spots.first.isFull, isFalse);
  });

  test('halves of a term may share an hour', () {
    ClassMeet half(DateTime from, DateTime to) => ClassMeet(
      weekday: 1,
      from: 540,
      to: 590,
      room: '',
      first: from,
      last: to,
    );
    final a = half(termStart, DateTime.utc(2027, 2, 28));
    final b = half(DateTime.utc(2027, 3), termEnd);
    expect(a.overlaps(b), isFalse);
    expect(a.overlaps(meet(1, 580, 600)), isTrue);
    expect(a.overlaps(meet(1, 590, 600)), isFalse);
  });

  test('no week overlaps and all of them are found', () {
    final slots = slotsOf([physics, algebra]);
    final weeks = WeekSolver(slots).solve();
    // 2 labs by 2 lectures without the lecture on the morning lab
    expect(weeks, hasLength(3));
    expect(weeks.where((week) => overlaps(slots, week)), isEmpty);
  });

  test('mornings bring every class forward, a later start does not', () {
    final fixed = course('ART 1', {
      'L': [
        section('1L', [meet(1, 960, 1010)]),
      ],
    });
    final free = course('BIO 1', {
      'L': [
        section('1L', [meet(1, 900, 950)]),
        section('2L', [meet(1, 660, 710)]),
      ],
    });
    final solver = WeekSolver(slotsOf([fixed, free]));
    expect(solver.solve(way: WeekWay.mornings).first, [0, 1]);
    expect(solver.solve(way: WeekWay.laterStart).first, [0, 0]);
  });

  test('a full class comes only after the weeks with seats', () {
    final early = section('1L', [meet(1, 540, 590)], taken: 10);
    final late = section('2L', [meet(5, 1000, 1050)]);
    final slots = slotsOf([
      physics,
      course('ART 1', {
        'L': [early, late],
      }),
    ]);
    final weeks = WeekSolver(slots).solve();
    expect(slots[2].spots[weeks.first[2]].sections.first.id, '2L');
  });

  test('the way decides the order', () {
    final slots = slotsOf([
      course('A 1', {
        'L': [
          section('1L', [meet(1, 540, 590)]),
        ],
      }),
      course('B 1', {
        'L': [
          section('1L', [meet(1, 900, 950)]),
          section('2L', [meet(2, 540, 590)]),
        ],
      }),
    ]);
    final solver = WeekSolver(slots);
    expect(solver.solve().first, [0, 0]);
    expect(solver.solve(way: WeekWay.fewerGaps).first, [0, 1]);
  });

  test('a locked class stays and near moves as little as it can', () {
    final slots = slotsOf([physics, algebra]);
    final solver = WeekSolver(slots);
    // the morning lab pushes the lecture of tuesday away
    final weeks = solver.solve(locks: {1: 0}, near: [0, 0, 0]);
    expect(weeks, [
      [0, 0, 1],
    ]);
    expect(solver.solve(near: [0, 1, 0]).first, [0, 1, 0]);
    expect(solver.open(1, locks: {2: 0}), {1});
  });

  test('nothing is made up when the courses cannot meet', () {
    final slots = slotsOf([
      algebra,
      course('B 1', {
        'L': [
          section('1L', [
            for (var day = 1; day < 6; day++) meet(day, 480, 1200),
          ]),
        ],
      }),
    ]);
    expect(WeekSolver(slots).solve(), isEmpty);
    expect(WeekSolver(slots).hasAny(), isFalse);
  });

  group('the timetable that ships', () {
    final shipped = ClassTimetable.parse(
      File('assets/schedule/classes.json').readAsStringSync(),
    ).termOf('826')!;

    List<WeekSlot> real(List<String> codes) =>
        slotsOf([for (final code in codes) shipped.courseOf(code)!]);

    test('gives weeks for a heavy term quickly', () {
      final slots = real([
        'MATH 162',
        'PHYS 162',
        'CSCI 152',
        'HST 100',
        'KAZ 201',
      ]);
      final watch = Stopwatch()..start();
      for (final way in WeekWay.values) {
        final solver = WeekSolver(slots);
        final weeks = solver.solve(way: way);
        expect(weeks, hasLength(maxWeeks));
        expect(weeks.where((week) => overlaps(slots, week)), isEmpty);
        for (var slot = 0; slot < slots.length; slot++) {
          solver.open(slot);
        }
      }
      expect(watch.elapsedMilliseconds, lessThan(5000));
    });

    // 30 random terms against a plain search through every week
    test('is as good as trying every week', () {
      final random = Random(7);
      for (var round = 0; round < 30; round++) {
        final courses = [...shipped.courses]..shuffle(random);
        final slots = slotsOf(courses.take(4).toList());
        final all = <Week>[];
        void go(Week week) {
          if (all.length > 3000) return;
          if (week.length == slots.length) {
            all.add(week);
            return;
          }
          final slot = week.length;
          for (var spot = 0; spot < slots[slot].spots.length; spot++) {
            final fits = [
              for (final (index, chosen) in week.indexed)
                !spotsClash(
                  slots[index].spots[chosen],
                  slots[slot].spots[spot],
                ),
            ].every((one) => one);
            if (fits) go([...week, spot]);
          }
        }

        go(const []);
        final weeks = WeekSolver(slots).solve();
        expect(weeks.isEmpty, all.isEmpty);
        if (all.isEmpty || all.length > 3000) continue;
        expect(weeks, hasLength(min(all.length, maxWeeks)));
        expect(
          fullOf(slots, weeks.first),
          all.map((week) => fullOf(slots, week)).reduce(min),
        );
      }
    });
  });
}
