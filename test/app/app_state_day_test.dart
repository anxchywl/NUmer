import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/home/home_fakes.dart';
import '../time_zones/session_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dexterous.com/flutter/local_notifications'),
          (call) async => null,
        );
  });
  useSessionStorage();

  late DateTime now;
  setUp(() async {
    now = DateTime(2026, 12, 2, 23);
    await Storage.saveCourses([course('math', 'Math')]);
    await study(DateTime(2026, 12, 1, 9));
    await study(DateTime(2026, 12, 2, 9));
  });

  Future<AppState> loaded() async {
    final state = AppState(now: () => now);
    addTearDown(state.dispose);
    await state.load();
    return state;
  }

  (int, int, int) seen(AppState state) =>
      (state.courses.length, state.todaySecondsFor('math'), state.streakCount);

  test('a forced load never shows less than before or after it', () async {
    final state = await loaded();
    expect(seen(state), (1, 1800, 2));
    final told = <Object>{};
    state.addListener(() => told.add(seen(state)));

    var isDone = false;
    unawaited(state.load(force: true).then((_) => isDone = true));
    while (!isDone) {
      told.add(seen(state));
      await Future<void>.delayed(Duration.zero);
    }

    expect(told, {(1, 1800, 2)});
  });

  test('a forced load takes over what a pull changed or removed', () async {
    final state = await loaded();
    await Storage.deleteCourse('math');
    await Storage.saveCourses([course('art', 'Art')]);
    await Storage.setProfileName('Ann');

    await state.load(force: true);

    expect(state.courses.single.id, 'art');
    expect(state.profileName, 'Ann');
    expect(state.minutesFor('art'), 0);
  });

  test('a new day clears today and counts the streak again, once', () async {
    final state = await loaded();
    var told = 0;
    state.addListener(() => told++);

    state.refreshDay();
    expect(told, 0);

    // asleep over midnight, no timer has fired
    now = DateTime(2026, 12, 3, 8);
    state.refreshDay();
    expect(seen(state), (1, 0, 2));
    state.refreshDay();
    expect(told, 1);
    expect(LocalDatabase.instance.openedDays(), isEmpty);

    now = DateTime(2026, 12, 5, 8);
    state.refreshDay();
    expect(state.streakCount, 0);
    expect(LocalDatabase.instance.openedDays(), isEmpty);
  });

  test('opening extends the legacy streak and a gap restarts it', () async {
    final state = await loaded();
    final db = LocalDatabase.instance;
    final uid = db.currentUid!;
    now = DateTime(2026, 12, 3, 8);
    await db.recordOpenedDay(uid, now);
    state.refreshStreak();
    expect(state.streakCount, 3);

    now = DateTime(2026, 12, 5, 8);
    await db.recordOpenedDay(uid, now);
    state.refreshStreak();
    expect(state.streakCount, 1);

    now = DateTime(2026, 12, 4, 8);
    await db.recordOpenedDay(uid, now);
    state.refreshStreak();
    expect(state.streakCount, 4);
    now = DateTime(2026, 12, 5, 8);
    state.refreshStreak();
    expect(state.streakCount, 5);
  });

  test('a new day after the account closed changes nothing', () async {
    final state = await loaded();
    now = now.addDays(1);
    final closing = Storage.closeForSignOut();
    // the boxes are still shutting here
    expect(LocalDatabase.instance.sessions(), isEmpty);
    state.refreshDay();
    await closing;
    state.refreshDay();
    expect(state.todaySecondsFor('math'), 1800);
  });
}
