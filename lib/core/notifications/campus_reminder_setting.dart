import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:numer_app/core/upcoming/upcoming_store.dart';

// the weekly reminder that piano room booking opens, it is no item on home
const pianoOpeningReminder = 'clavis:opening';

class CampusReminderSetting extends ChangeNotifier {
  CampusReminderSetting(this._prefs, {required UpcomingStore upcoming})
    : _upcoming = upcoming;

  final SharedPreferences _prefs;
  final UpcomingStore _upcoming;

  static String _key(String uid) => 'notifications_campus_v1_$uid';

  static String _openingKey(String uid) => 'clavis_opening_v1_$uid';

  bool isOn(String uid) => _prefs.getBool(_key(uid)) ?? true;

  Future<void> set(String uid, bool on) async {
    await _prefs.setBool(_key(uid), on);
    notifyListeners();
    if (!on) {
      await _upcoming.cancelRemindersForModules(uid, const {
        'clavis',
        'events',
      });
      await setPianoOpening(uid, false);
    }
  }

  bool isPianoOpeningOn(String uid) =>
      isOn(uid) && (_prefs.getBool(_openingKey(uid)) ?? false);

  // asking for a campus reminder switches them on again
  Future<void> setPianoOpening(String uid, bool on) async {
    if (!on) {
      await _prefs.remove(_openingKey(uid));
      await _upcoming.cancelReminder(pianoOpeningReminder);
      return;
    }
    await _prefs.setBool(_openingKey(uid), true);
    if (!isOn(uid)) await set(uid, true);
  }
}
