import 'dart:convert';

import 'package:numer_app/core/data/entities/entities.dart';

String _keyOf(DateTime day) => day.toIso8601String().substring(0, 10);

// a moment is another day in another zone, so each date is kept as a key with the moment it was
// made from; an older version moves only the moment, and then the key no longer counts
extension HabitDateKeys on LocalHabit {
  DateTime get startDate => _dayOf(0, startDateMs);

  DateTime? get endDate {
    final ms = endDateMs;
    return ms == null ? null : _dayOf(2, ms);
  }

  void setDates(DateTime start, DateTime? end) {
    final (oldStart, oldEnd) = (startDate, endDate);
    if (_keyOf(oldStart) != _keyOf(start)) {
      startDateMs = start.millisecondsSinceEpoch;
    }
    if (end == null || oldEnd == null || _keyOf(oldEnd) != _keyOf(end)) {
      endDateMs = end?.millisecondsSinceEpoch;
    }
    datesJson = jsonEncode([
      _keyOf(start),
      startDateMs,
      if (end != null) ...[_keyOf(end), endDateMs],
    ]);
  }

  DateTime _dayOf(int index, int ms) {
    final moment = DateTime.fromMillisecondsSinceEpoch(ms);
    if (datesJson.isEmpty) return moment;
    final kept = jsonDecode(datesJson) as List;
    if (kept.length < index + 2 || kept[index + 1] != ms) return moment;
    return DateTime.tryParse('${kept[index]}') ?? moment;
  }
}
