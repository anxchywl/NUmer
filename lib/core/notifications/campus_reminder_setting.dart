import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:numer_app/core/upcoming/upcoming_store.dart';

// the weekly reminder that piano room booking opens, it is no item on home
const pianoOpeningReminder = 'clavis:opening';

// schedules again what the modules keep, isOn turns false when it is switched off meanwhile
typedef RemindAgain = Future<void> Function(String uid, bool Function() isOn);

// what is planned already keeps the words it was planned with
typedef SayAgain = Future<void> Function(String uid, String language);

class CampusReminderSetting extends ChangeNotifier {
  CampusReminderSetting(
    this._prefs, {
    required UpcomingStore upcoming,
    RemindAgain? remindAgain,
    SayAgain? sayAgain,
  }) : _upcoming = upcoming,
       _remindAgain = remindAgain,
       _sayAgain = sayAgain;

  final SharedPreferences _prefs;
  final UpcomingStore _upcoming;
  final RemindAgain? _remindAgain;
  final SayAgain? _sayAgain;
  Future<void>? _lastSaid;

  static String _key(String uid) => 'notifications_campus_v1_$uid';

  static String _telegramKey(String uid) => 'events_telegram_v1_$uid';

  static String _openingKey(String uid) => 'clavis_opening_v1_$uid';

  static String _languageKey(String uid) => 'campus_language_v1_$uid';

  bool isOn(String uid) => _prefs.getBool(_key(uid)) ?? true;

  Future<void> set(String uid, bool on) async {
    await _prefs.setBool(_key(uid), on);
    notifyListeners();
    if (on) {
      await _remindAgain?.call(uid, () => remindsOfEvents(uid));
      return;
    }
    await _upcoming.cancelRemindersForModules(uid, const {'clavis', 'events'});
    await setPianoOpening(uid, false);
  }

  // one change after the other, so the last language stays
  Future<void> speak(String uid, String language) =>
      _lastSaid = _speakAfter(_lastSaid, uid, language);

  Future<void> _speakAfter(
    Future<void>? last,
    String uid,
    String language,
  ) async {
    // also the first one waits, the caller may still be building
    await last;
    if (_prefs.getString(_languageKey(uid)) == language) return;
    if (isOn(uid)) await _sayAgain?.call(uid, language);
    await _prefs.setString(_languageKey(uid), language);
  }

  bool remindsOfEvents(String uid) =>
      isOn(uid) && !(_prefs.getBool(_telegramKey(uid)) ?? false);

  // the bot reminds of events instead, the events server keeps the choice
  Future<void> leaveEventsToTelegram(String uid, bool isLeft) async {
    if ((_prefs.getBool(_telegramKey(uid)) ?? false) == isLeft) return;
    if (isLeft) {
      await _prefs.setBool(_telegramKey(uid), true);
      await _upcoming.cancelRemindersForModules(uid, const {'events'});
      return;
    }
    await _prefs.remove(_telegramKey(uid));
    if (isOn(uid)) await _remindAgain?.call(uid, () => remindsOfEvents(uid));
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
