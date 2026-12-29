import 'package:numer_app/core/data/entities/entities.dart';
import 'package:numer_app/core/data/storage/class_plan_storage.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/core/data/storage/user_storage.dart';
import 'package:numer_app/core/data/sync/user_sync.dart';
import 'package:numer_app/core/notifications/notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

bool hasUnsyncedChanges(LocalDatabase db) =>
    (db.userDocOrNull?.dirty ?? false) ||
    db.dirtyCourses().isNotEmpty ||
    db.dirtySessions().isNotEmpty ||
    db.dirtyGoals().isNotEmpty ||
    db.dirtyHabits().isNotEmpty ||
    db.dirtyHabitHistory().isNotEmpty ||
    db.dirtyHabitCategories().isNotEmpty ||
    db.dirtyCourseGrades().isNotEmpty ||
    db.dirtySemesters().isNotEmpty ||
    db.dirtyClassPlans().isNotEmpty;

bool _isSessionPreference(String key) =>
    key.startsWith('timer_planned_') ||
    key.startsWith('progress_') ||
    key == 'onboarded_credits_v1' ||
    key == 'themeMode' ||
    key == 'device_id';

// modules keep per-account drafts and history under their own prefix
bool _isModulePreference(String key, String uid) =>
    key.startsWith('muto_v1_${uid}_') || key == ClassPlanStorage.choiceKey(uid);

Future<void> _clearUserPreferences(String uid) async {
  UserStorage.setCurrentUser(uid);
  final userStorage = await UserStorage.getInstance();
  await userStorage.clearUserData();
  UserStorage.setCurrentUser(null);

  final prefs = await SharedPreferences.getInstance();
  final keys = prefs
      .getKeys()
      .where(
        (key) => _isSessionPreference(key) || _isModulePreference(key, uid),
      )
      .toList();
  for (final key in keys) {
    await prefs.remove(key);
  }
  await prefs.remove('fcm_saved_token_$uid');
  await prefs.remove('muto_rules_accepted_v1_$uid');
  await prefs.remove('events_telegram_v1_$uid');
  await prefs.remove('notifications_campus_v1_$uid');
  await prefs.remove('clavis_opening_v1_$uid');
  await prefs.remove('campus_language_v1_$uid');
  await prefs.remove('fcm_saved_at_$uid');
  // older versions saved the address under this key
  await prefs.remove('email_index_written_$uid');
}

// erase is false only for a sign-out with unsynced changes, which stay on the device for the next sign-in
Future<void> closeLocalUserData(String uid, {required bool erase}) async {
  await Storage.closeForSignOut();
  if (erase) await Storage.eraseUser(uid);
  await _clearUserPreferences(uid);
}

// choices kept only on this device, they outlive a sign-out but not the account
Future<void> _forgetDeviceChoices(String uid) async {
  final prefs = await SharedPreferences.getInstance();
  for (final key in [
    'home_layout_v1_$uid',
    'home_tour_done_v1_$uid',
    'home_news_read_v1_$uid',
    'market_hidden_v1_$uid',
    'gpa_target_v1_$uid',
    'gpa_semester_v1_$uid',
    'course_half_v1_$uid',
    'streak_opening_day_v1_$uid',
    'streak_opening_count_v1_$uid',
    'streak_opening_days_v2_$uid',
  ]) {
    await prefs.remove(key);
  }
}

Future<void> eraseDeletedAccount(String uid) async {
  await closeLocalUserData(uid, erase: true);
  await _forgetDeviceChoices(uid);
  await Notifs.cancelAll();
}

// what the gate knows of an account until its document arrives
Map<String, dynamic> cachedProfile(LocalUserDoc doc) => {
  'profileName': doc.profileName,
  'displayName': doc.profileName,
  'profileComplete': doc.profileComplete,
  'onboardingCompleted': doc.onboardingCompleted,
  'setupPending': LocalDatabase.instance.getMeta(setupPendingMetaKey) == true,
};

Map<String, dynamic> completedProfile(String name) => {
  'profileName': name,
  'displayName': name,
  'profileComplete': true,
  'onboardingCompleted': true,
};

// firebase reports a sign-out late, by then the next account may be open
Future<bool> closeSignedOutUser(
  String uid, {
  Future<void> Function()? stopSync,
}) async {
  final db = LocalDatabase.instance;
  if (db.currentUid != uid) return false;
  await stopSync?.call();
  if (db.currentUid != uid) return false;
  await closeLocalUserData(uid, erase: !hasUnsyncedChanges(db));
  return true;
}
