import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:numer_app/core/upcoming/upcoming_store.dart';

class CampusReminderSetting extends ChangeNotifier {
  CampusReminderSetting(this._prefs, {required UpcomingStore upcoming})
    : _upcoming = upcoming;

  final SharedPreferences _prefs;
  final UpcomingStore _upcoming;

  static String _key(String uid) => 'notifications_campus_v1_$uid';

  bool isOn(String uid) => _prefs.getBool(_key(uid)) ?? true;

  Future<void> set(String uid, bool on) async {
    await _prefs.setBool(_key(uid), on);
    notifyListeners();
    if (!on) {
      await _upcoming.cancelRemindersForModules(uid, const {
        'clavis',
        'events',
      });
    }
  }
}
