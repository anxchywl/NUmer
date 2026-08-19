import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/entities.dart';
import 'package:numer_app/core/data/local_database.dart';

bool hasStudiedOn(Iterable<LocalSession> sessions, DateTime day) {
  final start = day.millisecondsSinceEpoch;
  final end = day.addDays(1).millisecondsSinceEpoch;
  return sessions.any(
    (session) => session.startUtcMs >= start && session.startUtcMs < end,
  );
}

bool localStudiedOn(DateTime day) =>
    hasStudiedOn(LocalDatabase.instance.sessions(), day);
