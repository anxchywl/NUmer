extension CalendarDays on DateTime {
  DateTime get startOfDay => DateTime(year, month, day);

  // local midnight that many calendar days away, a day is not always 24 hours
  DateTime addDays(int days) => DateTime(year, month, day + days);

  int get dayNumber => year * 10000 + month * 100 + day;

  // utc dates have no clock changes, so the difference is whole days
  int calendarDaysSince(DateTime earlier) => DateTime.utc(
    year,
    month,
    day,
  ).difference(DateTime.utc(earlier.year, earlier.month, earlier.day)).inDays;
}

bool isDayNumber(int number) {
  final year = number ~/ 10000;
  if (year < 1 || year > 9999) return false;
  return DateTime.utc(year, number ~/ 100 % 100, number % 100).dayNumber ==
      number;
}

int calendarStreak(Set<int> days, DateTime today) {
  const oneDay = Duration(days: 1);
  var day = DateTime.utc(today.year, today.month, today.day);
  if (!days.contains(day.dayNumber)) day = day.subtract(oneDay);
  var count = 0;
  while (days.contains(day.dayNumber)) {
    count++;
    day = day.subtract(oneDay);
  }
  return count;
}
