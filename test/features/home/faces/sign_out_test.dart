import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/storage.dart';
import 'package:numer_app/core/data/sync_service.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/features/home/faces/home_face.dart';
import 'package:numer_app/features/home/faces/week/week_face_data.dart';
import 'package:numer_app/features/home/faces/week/week_face_loader.dart';
import 'package:numer_app/features/home/faces/week/week_face_view.dart';
import 'package:numer_app/features/home/grid/home_widget.dart';
import 'package:numer_app/features/home/header/studied_today.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../time_zones/session_storage.dart';
import '../../gradus/grades_screen_fakes.dart';
import '../home_fakes.dart';
import 'face_harness.dart';

class _Auth extends FakeAuth {
  bool isGone = false;

  void leave() {
    isGone = true;
    notifyListeners();
  }

  @override
  User? get currentUser => isGone ? null : super.currentUser;
}

class _Habits extends HabitService {
  final asked = <String>[];

  @override
  Stream<List<Habit>> habitsStream(String userId) {
    asked.add(userId);
    return super.habitsStream(userId);
  }
}

void main() {
  setUpAll(() {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dexterous.com/flutter/local_notifications'),
          (call) async => null,
        );
  });
  useSessionStorage();

  late AppState state;
  late _Auth auth;
  late FakeSync sync;
  late _Habits habits;

  Future<void> pumpFaces(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    auth = _Auth();
    sync = FakeSync();
    habits = _Habits();
    await tester.runAsync(() async {
      await Storage.saveCourses([course('math', 'Math')]);
      final now = DateTime.now();
      await study(DateTime(now.year, now.month, now.day), minutes: 1);
      state = AppState();
      await state.load();
    });
    await pumpFace(
      tester,
      FittedBox(
        child: Column(
          children: [
            for (final kind in [
              HomeWidgetKind.today,
              HomeWidgetKind.habits,
              HomeWidgetKind.upcoming,
              HomeWidgetKind.week,
            ])
              HomeFace(
                kind: kind,
                size: HomeWidgetSize.small,
                actions: FaceCalls().actions(),
              ),
          ],
        ),
      ),
      providers: [
        ChangeNotifierProvider<AppState>.value(value: state),
        ChangeNotifierProvider<SyncService>.value(value: sync),
        ChangeNotifierProvider<AuthController>.value(value: auth),
        ...gradeProviders(),
        ChangeNotifierProvider<UpcomingStore>(
          create: (_) => UpcomingStore(prefs, cancelNotification: (_) async {}),
        ),
        Provider<HabitService>.value(value: habits),
      ],
    );
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
  }

  Future<void> leavesQuietly(WidgetTester tester) async {
    await tester.pump(const Duration(minutes: 6));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  }

  // the order of a sign-out from settings, home is still mounted under it
  testWidgets('signing out under the tiles is quiet', (tester) async {
    await pumpFaces(tester);
    auth.leave();
    await tester.pump();
    await tester.runAsync(Storage.closeForSignOut);
    state.unload();
    await leavesQuietly(tester);
  });

  testWidgets('the tiles keep what they show before storage closes', (
    tester,
  ) async {
    await pumpFaces(tester);
    WeekFaceData shown() =>
        tester.widget<WeekFaceView>(find.byType(WeekFaceView)).data;
    final before = shown();

    auth.leave();
    state.unload();
    await tester.pump();
    await tester.pump();

    expect(shown(), same(before));
    expect(habits.asked, ['u1']);
    await tester.runAsync(Storage.closeForSignOut);
    await leavesQuietly(tester);
  });

  // deleting the account closes storage while the account is still there
  testWidgets('storage that closes first is quiet too', (tester) async {
    await pumpFaces(tester);
    await tester.runAsync(() async {
      final closing = Storage.closeForSignOut();
      for (final listener in [...sync.listeners]) {
        unawaited(listener());
      }
      localStudiedOn(DateTime.now());
      await closing;
    });
    await tester.pump();
    state.unload();
    auth.leave();
    await leavesQuietly(tester);
  });

  test('storage that closes during a read of the week is quiet', () async {
    await Storage.saveCourses([course('math', 'Math')]);
    final state = AppState();
    addTearDown(state.dispose);
    await state.load();
    final reading = loadWeekFace(state, DateTime.now());
    final closing = Storage.closeForSignOut();
    expect((await reading).days, hasLength(91));
    await closing;
  });
}
