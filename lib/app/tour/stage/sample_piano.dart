import 'package:piano_room_feature/piano_room_feature.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'sample_state.dart';

PianoRoomFeature samplePiano(String name, DateTime today) {
  tzdata.initializeTimeZones();
  final policy = PianoRoomPolicy(location: tz.getLocation('Asia/Almaty'));
  final monday = policy.mondayOf(today.add(const Duration(days: 7)));
  final opens = policy.opensAt(monday).add(const Duration(minutes: 15));
  final session = PianoRoomSession(
    studentId: tourUid,
    displayName: name,
    email: '',
  );
  return PianoRoomFeature(
    session: session,
    repository: _TourPiano(policy, opens, monday),
    policy: policy,
    now: () => opens,
  );
}

class _TourPiano implements PianoRoomRepository {
  _TourPiano(this.policy, this.now, DateTime monday) {
    for (final (day, hour) in [(0, 10), (1, 13), (2, 11), (4, 16), (5, 12)]) {
      final start = policy.date(
        monday.year,
        monday.month,
        monday.day + day,
        hour,
      );
      _bookings.add(_booking(start, 'tour-piano-friend', 'busy-$day'));
    }
  }

  final PianoRoomPolicy policy;
  final DateTime now;
  final _bookings = <PianoRoomBooking>[];
  final _requests = <String, PianoRoomBooking>{};

  PianoRoomBooking _booking(DateTime start, String student, String id) =>
      PianoRoomBooking(
        id: id,
        slotId: start.toUtc().toIso8601String(),
        studentId: student,
        start: start,
        end: start.add(const Duration(hours: 1)),
      );

  @override
  Future<PianoRoomWeek> loadWeek(DateTime monday) async => policy.schedule(
    monday: monday,
    now: now,
    studentId: tourUid,
    bookings: _bookings,
    effectiveLimit: policy.defaultLimit,
  );

  @override
  Future<PianoRoomBooking> book({
    required String slotId,
    required String requestId,
  }) async {
    final previous = _requests[requestId];
    if (previous != null) return previous;
    final start = policy.local(DateTime.parse(slotId));
    final week = await loadWeek(policy.mondayOf(start));
    final slot = week.days
        .expand((day) => day.slots)
        .firstWhere((slot) => slot.id == slotId);
    policy.validateBooking(slot, week.quota, now);
    final booking = _booking(start, tourUid, 'tour-booking-$requestId');
    _requests[requestId] = booking;
    _bookings.add(booking);
    return booking;
  }

  @override
  Future<void> release(String bookingId) async {
    final index = _bookings.indexWhere((booking) => booking.id == bookingId);
    if (index < 0) return;
    _bookings[index] = policy.transition(
      _bookings[index],
      BookingStatus.released,
      studentId: tourUid,
      now: now,
    );
  }
}
