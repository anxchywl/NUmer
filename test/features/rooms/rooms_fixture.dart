import 'package:numer_app/features/rooms/room_schedule.dart';
import 'package:numer_app/features/rooms/room_schedule_source.dart';

final termStart = DateTime.utc(2027, 1, 11);
final termEnd = DateTime.utc(2027, 4, 23);

// a wednesday of the term
final wednesday = DateTime.utc(2027, 1, 20);

RoomLesson lesson(int from, int to, {int weekday = 3, DateTime? last}) =>
    RoomLesson(
      weekday: weekday,
      from: from,
      to: to,
      first: termStart,
      last: last ?? termEnd,
    );

CampusRoom room(
  String name,
  List<RoomLesson> lessons, {
  String block = '3',
  int seats = 40,
  bool isOnPortal = true,
}) => CampusRoom(
  name: name,
  block: block,
  seats: seats,
  isOnPortal: isOnPortal,
  lessons: lessons,
);

RoomSchedule schedule({
  DateTime? checkedAt,
  List<CampusRoom>? rooms,
}) => RoomSchedule(
  checkedAt: checkedAt ?? DateTime.utc(2027, 1, 20, 3),
  terms: [RoomTerm(from: termStart, to: termEnd, rooms: rooms ?? sampleRooms)],
  periods: [
    (from: DateTime.utc(2027, 3), to: DateTime.utc(2027, 3, 8), isExams: false),
    (
      from: DateTime.utc(2027, 4, 26),
      to: DateTime.utc(2027, 5, 6),
      isExams: true,
    ),
  ],
);

final sampleRooms = [
  room('3.302', [lesson(540, 650), lesson(720, 770)], seats: 76),
  room('3.303', [lesson(840, 890)], seats: 24),
  room('3.309', [lesson(1020, 1130)]),
  room('3.320', [lesson(540, 590)], isOnPortal: false),
  room('3.308', const [], seats: 0),
  room('(C3) 1009', [lesson(540, 590)], block: 'C3', isOnPortal: false),
];

class FakeRooms implements RoomScheduleSource {
  FakeRooms(this._saved, {this.newer});

  final RoomSchedule _saved;
  RoomSchedule? newer;
  int reads = 0;

  @override
  Future<RoomSchedule> saved() async {
    reads++;
    return _saved;
  }

  @override
  Future<RoomSchedule?> latest() async => newer;
}
