import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';

String dateKey(DateTime d) {
  return "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
}

int weekStartOffset(DateTime date, WeekStart weekStart) {
  if (weekStart == WeekStart.monday) {
    return (date.weekday - DateTime.monday).clamp(0, 6);
  }
  return date.weekday % 7;
}

bool isFutureDate(DateTime date) {
  final today = DateTime.now();
  final todayMidnight = DateTime(today.year, today.month, today.day);
  final dateMidnight = DateTime(date.year, date.month, date.day);
  return dateMidnight.isAfter(todayMidnight);
}

// the seven days of the week that holds the given day
List<DateTime> weekDatesFor(DateTime today, WeekStart weekStart) {
  final offset = weekStartOffset(today, weekStart);
  final start = today.addDays(-offset);
  return List.generate(7, (i) => start.addDays(i));
}

// 30 days back, today and 30 days forward
List<DateTime> datePickerDates(DateTime today) =>
    List.generate(61, (i) => today.addDays(i - 30));
