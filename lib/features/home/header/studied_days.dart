import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/entities.dart';
import 'package:numer_app/core/data/local_database.dart';

const studiedDaysShown = 7;

// one bit per day, the lowest is today, so a listener can compare it cheaply
int studiedDaysMask(Iterable<LocalSession> sessions, DateTime today) {
  final starts = [
    for (var back = 0; back < studiedDaysShown; back++)
      today.addDays(-back).millisecondsSinceEpoch,
  ];
  final end = today.addDays(1).millisecondsSinceEpoch;
  var mask = 0;
  for (final session in sessions) {
    final start = session.startUtcMs;
    if (start < starts.last || start >= end) continue;
    mask |= 1 << starts.indexWhere((day) => start >= day);
  }
  return mask;
}

int localStudiedDays(DateTime today) =>
    studiedDaysMask(LocalDatabase.instance.sessions(), today);

bool studiedDaysAgo(int mask, int back) => mask & (1 << back) != 0;
