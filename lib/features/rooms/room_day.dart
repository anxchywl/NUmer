import 'room_schedule.dart';

const roomDayStart = 8 * 60;
const roomDayEnd = 21 * 60;
const _soon = 60;

typedef DayPiece = ({MinuteSpan span, bool isQuiet});

// the campus clock whatever the zone of the phone, astana has no clock changes
({DateTime day, int minute}) campusTime(DateTime now) {
  final there = now.toUtc().add(const Duration(hours: 5));
  return (
    day: DateTime.utc(there.year, there.month, there.day),
    minute: there.hour * 60 + there.minute,
  );
}

// one room on one day
class RoomDay {
  RoomDay(this.room, DateTime day) : _busy = room.busyOn(day);

  final CampusRoom room;
  final List<MinuteSpan> _busy;

  bool isQuietAt(int minute) =>
      !_busy.any((span) => span.from <= minute && minute < span.to);

  // null when no class comes any more
  int? quietUntil(int minute) =>
      _busy.where((span) => span.from > minute).firstOrNull?.from;

  // null while no class is on
  int? busyUntil(int minute) => _busy
      .where((span) => span.from <= minute && minute < span.to)
      .firstOrNull
      ?.to;

  List<DayPiece> get pieces {
    final found = <DayPiece>[];
    var at = roomDayStart;
    for (final span in _busy) {
      if (span.from > at) {
        found.add((span: (from: at, to: span.from), isQuiet: true));
      }
      found.add((span: span, isQuiet: false));
      at = span.to;
    }
    if (at < roomDayEnd) {
      found.add((span: (from: at, to: roomDayEnd), isQuiet: true));
    }
    return found;
  }
}

class BlockNow {
  BlockNow(Iterable<CampusRoom> rooms, DateTime day, int minute) {
    final days = [for (final room in rooms) RoomDay(room, day)];
    int until(RoomDay room) => room.quietUntil(minute) ?? 24 * 60;
    // rooms that stay quiet equally long keep the order of their numbers
    int byTime(int Function(RoomDay) time, RoomDay a, RoomDay b) {
      final order = time(a).compareTo(time(b));
      return order != 0 ? order : days.indexOf(a).compareTo(days.indexOf(b));
    }

    quiet = days.where((room) => room.isQuietAt(minute)).toList()
      ..sort((a, b) => byTime((room) => -until(room), a, b));
    soon =
        days
            .where(
              (room) => (room.busyUntil(minute) ?? 24 * 60) <= minute + _soon,
            )
            .toList()
          ..sort((a, b) => byTime((room) => room.busyUntil(minute)!, a, b));
  }

  // the longest without classes first
  late final List<RoomDay> quiet;

  // a class ends within the hour
  late final List<RoomDay> soon;
}

// the portal books by quarters, a time that began is over
MinuteSpan bookable(MinuteSpan span, {int? now}) {
  final from = now == null || now <= span.from ? span.from : now;
  return (from: (from / 15).ceil() * 15, to: span.to);
}
