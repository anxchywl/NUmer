// the zone comes from TZ at process start, scripts/check_time_zones.sh sets it
String? skipUnlessOffsets(int januaryHours, int julyHours) {
  final january = DateTime(2026, 1, 1).timeZoneOffset;
  final july = DateTime(2026, 7, 1).timeZoneOffset;
  if (january == Duration(hours: januaryHours) &&
      july == Duration(hours: julyHours)) {
    return null;
  }
  return 'needs another TZ, see scripts/check_time_zones.sh';
}
