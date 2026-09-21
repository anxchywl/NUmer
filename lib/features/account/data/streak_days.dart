import 'package:shared_preferences/shared_preferences.dart';

import 'package:numer_app/core/data/calendar_days.dart';

const _dayKey = 'streak_opening_day_v1_';
const _countKey = 'streak_opening_count_v1_';

// the last day each account saw its streak open, and what it showed
class StreakDays {
  StreakDays(this._prefs);

  final SharedPreferences _prefs;

  bool wasShown(String uid, DateTime day) =>
      _prefs.getInt('$_dayKey$uid') == _numberOf(day);

  int? lastCount(String uid) => _prefs.getInt('$_countKey$uid');

  Future<void> remember(String uid, DateTime day, int count) async {
    // what is remembered is there at once, the writes may finish later
    await Future.wait([
      _prefs.setInt('$_dayKey$uid', _numberOf(day)),
      _prefs.setInt('$_countKey$uid', count),
    ]);
  }

  static int _numberOf(DateTime day) {
    final date = day.startOfDay;
    return date.year * 10000 + date.month * 100 + date.day;
  }
}
