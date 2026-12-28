part of 'local_database.dart';

const _openedDayPrefix = 'opened_day_v1_';

extension LocalDatabaseOpenedDays on LocalDatabase {
  Set<int> openedDays() => _openedDayVersions().keys.toSet();

  // days with a study session count as opened
  Set<int> activeDays() => _currentUid == null
      ? {}
      : {
          ...openedDays(),
          for (final session in sessions())
            DateTime.fromMillisecondsSinceEpoch(session.startUtcMs).dayNumber,
        };

  Map<int, int> dirtyOpenedDays() =>
      _openedDayVersions()..removeWhere((_, updatedAtMs) => updatedAtMs == 0);

  Future<bool> recordOpenedDay(String uid, DateTime date) async {
    final box = _currentUid == uid ? _metaBox : null;
    final day = date.dayNumber;
    if (box == null || !isDayNumber(day)) return false;
    final key = '$_openedDayPrefix$day';
    if (box.containsKey(key)) return false;
    final now = _now();
    await box.put(key, now > 0 ? now : 1);
    return true;
  }

  Future<void> mergeOpenedDays(String uid, Iterable<int> days) async {
    final box = _currentUid == uid ? _metaBox : null;
    if (box == null) return;
    await box.putAll({
      for (final day in days)
        if (isDayNumber(day) && !box.containsKey('$_openedDayPrefix$day'))
          '$_openedDayPrefix$day': 0,
    });
  }

  Future<void> acknowledgeOpenedDays(String uid, Map<int, int> sent) async {
    final box = _currentUid == uid ? _metaBox : null;
    if (box == null) return;
    await box.putAll({
      for (final MapEntry(key: day, value: version) in sent.entries)
        if (box.get('$_openedDayPrefix$day') == version)
          '$_openedDayPrefix$day': 0,
    });
  }

  Map<int, int> _openedDayVersions() {
    final box = _currentUid == null ? null : _metaBox;
    if (box == null) return {};
    return {
      for (final key in box.keys.whereType<String>())
        if (key.startsWith(_openedDayPrefix))
          int.parse(key.substring(_openedDayPrefix.length)):
              box.get(key) as int,
    };
  }
}
