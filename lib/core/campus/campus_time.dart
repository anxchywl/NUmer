// the campus clock whatever the zone of the phone, astana has no clock changes
({DateTime day, int minute}) campusTime(DateTime now) {
  final there = now.toUtc().add(const Duration(hours: 5));
  return (
    day: DateTime.utc(there.year, there.month, there.day),
    minute: there.hour * 60 + there.minute,
  );
}
