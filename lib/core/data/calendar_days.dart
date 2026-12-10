extension CalendarDays on DateTime {
  DateTime get startOfDay => DateTime(year, month, day);

  // local midnight that many calendar days away, a day is not always 24 hours
  DateTime addDays(int days) => DateTime(year, month, day + days);

  // utc dates have no clock changes, so the difference is whole days
  int calendarDaysSince(DateTime earlier) => DateTime.utc(
    year,
    month,
    day,
  ).difference(DateTime.utc(earlier.year, earlier.month, earlier.day)).inDays;
}

int studyStreak(Set<DateTime> studyDays, DateTime today) {
  var day = studyDays.contains(today) ? today : today.addDays(-1);
  var count = 0;
  while (studyDays.contains(day)) {
    count++;
    day = day.addDays(-1);
  }
  return count;
}
