import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/campus/campus_time.dart';
import 'package:numer_app/features/rooms/room_day.dart';
import 'package:numer_app/features/rooms/room_schedule.dart';

import 'rooms_fixture.dart';

void main() {
  test('the shipped timetable is readable and names every block', () {
    final shipped = RoomSchedule.parse(
      File('assets/rooms/schedule.json').readAsStringSync(),
    );
    final term = shipped.terms.first;
    expect(term.rooms.length, greaterThan(100));
    expect(term.rooms.where((room) => room.isOnPortal).length, 112);
    expect(RoomSchedule.blocksOf(term), [
      '2',
      '3',
      '3E',
      '5',
      '5E',
      '6',
      '7',
      '7E',
      '8',
      '9',
      'C3',
      'NUSOM',
      'halls',
    ]);
  });

  test('another version is refused', () {
    expect(
      () => RoomSchedule.parse('{"version":2}'),
      throwsA(isA<FormatException>()),
    );
  });

  test('a day is of the term, the exams or off', () {
    final sample = schedule();
    expect(sample.kindOf(wednesday), CampusDayKind.classes);
    expect(sample.kindOf(termStart), CampusDayKind.classes);
    expect(sample.kindOf(termEnd), CampusDayKind.classes);
    expect(sample.kindOf(DateTime.utc(2027, 1, 10)), CampusDayKind.off);
    expect(sample.kindOf(DateTime.utc(2027, 3, 8)), CampusDayKind.off);
    expect(sample.kindOf(DateTime.utc(2027, 5, 6)), CampusDayKind.exams);
  });

  test('the next day with classes passes over a break', () {
    final sample = schedule();
    expect(sample.nextClassDay(DateTime.utc(2026, 12, 27)), termStart);
    expect(sample.nextClassDay(wednesday), wednesday);
    expect(
      sample.nextClassDay(DateTime.utc(2027, 3, 2)),
      DateTime.utc(2027, 3, 9),
    );
    expect(sample.nextClassDay(DateTime.utc(2027, 4, 24)), isNull);
  });

  test('classes that follow each other are joined', () {
    final busy = room('a', [
      lesson(600, 650),
      lesson(540, 590),
      lesson(560, 580),
      lesson(720, 770),
      lesson(900, 950, weekday: 4),
      lesson(900, 950, last: DateTime.utc(2027, 1, 19)),
    ]).busyOn(wednesday);
    expect(busy, [(from: 540, to: 650), (from: 720, to: 770)]);
  });

  test('the campus clock does not follow the phone', () {
    final late = campusTime(DateTime.utc(2027, 1, 19, 19, 5));
    expect(late, (day: wednesday, minute: 5));
  });

  test('a class holds its first minute and not its last', () {
    final day = RoomDay(room('a', [lesson(600, 650)]), wednesday);
    expect(day.isQuietAt(599), isTrue);
    expect(day.isQuietAt(600), isFalse);
    expect(day.isQuietAt(649), isFalse);
    expect(day.isQuietAt(650), isTrue);
    expect(day.quietUntil(599), 600);
    expect(day.quietUntil(650), isNull);
    expect(day.busyUntil(600), 650);
  });

  test('the pieces cover the day without a gap', () {
    final pieces = RoomDay(
      room('a', [lesson(480, 530), lesson(1080, 1320)]),
      wednesday,
    ).pieces;
    expect(pieces, [
      (span: (from: 480, to: 530), isQuiet: false),
      (span: (from: 530, to: 1080), isQuiet: true),
      (span: (from: 1080, to: 1320), isQuiet: false),
    ]);
  });

  test('bookable and long quiet rooms lead, the busy follow by their end', () {
    final block = BlockNow(
      [
        room('a', [lesson(800, 850)]),
        room('b', [lesson(540, 590)]),
        room('c', [lesson(700, 780)]),
        room('d', [lesson(700, 900)]),
        room('e', [lesson(540, 590)]),
        room('f', const [], isOnPortal: false),
      ],
      wednesday,
      730,
    );
    expect(
      [for (final day in block.quiet) day.room.name],
      ['b', 'e', 'a', 'f'],
    );
    expect([for (final day in block.busy) day.room.name], ['c', 'd']);
  });

  test('a booking begins at the next quarter', () {
    expect(bookable((from: 650, to: 720)), (from: 660, to: 720));
    expect(bookable((from: 600, to: 720), now: 661), (from: 675, to: 720));
    expect(bookable((from: 600, to: 720), now: 660), (from: 660, to: 720));
  });
}
