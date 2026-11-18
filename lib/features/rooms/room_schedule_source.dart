import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

import 'room_schedule.dart';

abstract interface class RoomScheduleSource {
  // what is on the device, at once
  Future<RoomSchedule> saved();

  // null when there is nothing newer to get
  Future<RoomSchedule?> latest();
}

class FirestoreRoomSchedule implements RoomScheduleSource {
  const FirestoreRoomSchedule();

  static const _asset = 'assets/rooms/schedule.json';

  @override
  Future<RoomSchedule> saved() async {
    final shipped = RoomSchedule.parse(await rootBundle.loadString(_asset));
    final cached = await _read(Source.cache);
    return cached != null && cached.checkedAt.isAfter(shipped.checkedAt)
        ? cached
        : shipped;
  }

  @override
  Future<RoomSchedule?> latest() => _read(Source.server);

  Future<RoomSchedule?> _read(Source source) async {
    try {
      final doc = await FirebaseFirestore.instance
          .doc('roomSchedule/current')
          .get(GetOptions(source: source));
      final data = doc.data();
      if (data == null) return null;
      return RoomSchedule.parse(
        data['data'] as String,
        checkedAt: (data['checkedAt'] as Timestamp).toDate(),
      );
    } on FirebaseException {
      // offline, not cached yet or not deployed, the copy at hand stays
      return null;
    } on FormatException {
      // written for a newer app
      return null;
    }
  }
}
