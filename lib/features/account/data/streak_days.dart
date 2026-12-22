import 'package:shared_preferences/shared_preferences.dart';

import 'package:numer_app/core/data/calendar_days.dart';

const _legacyDayKey = 'streak_opening_day_v1_';
const _daysKey = 'streak_opening_days_v2_';

class StreakDays {
  StreakDays(this._prefs);

  final SharedPreferences _prefs;

  bool wasShown(String uid, DateTime day) =>
      _prefs.getInt('$_legacyDayKey$uid') == day.dayNumber ||
      (_prefs.getStringList('$_daysKey$uid') ?? []).contains(
        day.dayNumber.toString(),
      );

  Future<void> remember(String uid, DateTime day) async {
    final key = '$_daysKey$uid';
    await _prefs.setStringList(key, [
      ..._prefs.getStringList(key) ?? [],
      day.dayNumber.toString(),
    ]);
  }
}
