import 'package:shared_preferences/shared_preferences.dart';

// how long a timer was asked to run, AppState and its notifications read the same key
abstract final class TimerPlan {
  static String _key(String courseId) => 'timer_planned_$courseId';

  static Future<int?> load(String courseId) async =>
      (await SharedPreferences.getInstance()).getInt(_key(courseId));

  static Future<void> save(String courseId, int seconds) async =>
      (await SharedPreferences.getInstance()).setInt(_key(courseId), seconds);

  static Future<void> clear(String courseId) async =>
      (await SharedPreferences.getInstance()).remove(_key(courseId));
}
