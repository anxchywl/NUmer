import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/features/habits/habits.dart';

DateTime day(int ago) => DateTime.now().addDays(-ago);

// ids come from the server library, which is not there in a test
class LocalHabits extends HabitService {
  var _made = 0;

  @override
  // ignore: invalid_use_of_protected_member
  String newHabitId(String uid) => 'h${_made++}';
}

Habit draft(
  String name, {
  HabitType type = HabitType.yesNo,
  double target = 1,
  HabitComparator comparator = HabitComparator.atLeast,
  HabitFrequencyType frequency = HabitFrequencyType.daily,
  Set<int> days = const {},
  int work = 0,
  int? goal,
  HabitPeriod? period,
  DateTime? start,
  DateTime? end,
  List<String> courses = const [],
}) => Habit(
  id: '',
  name: name,
  color: Colors.indigo,
  iconCodePoint: Icons.star.codePoint,
  iconFamily: 'MaterialIcons',
  category: 'Study',
  type: type,
  targetValue: target,
  comparator: comparator,
  frequencyType: frequency,
  weekDays: days,
  intervalDays: work,
  frequencyGoal: goal,
  frequencyPeriod: period,
  startDate: start ?? day(30),
  endDate: end,
  createdAt: DateTime(2026),
  connectedCourseIds: courses,
);

var _users = 0;

// opens storage for a new account before each test, its uid is what this returns
String Function() useHabitStorage() {
  late Directory directory;
  var uid = '';
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    directory = await Directory.systemTemp.createTemp('habits');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => directory.path,
        );
  });
  setUp(() async {
    uid = 'habits${_users++}';
    await Storage.configureForUser(uid);
  });
  tearDownAll(() async {
    await Storage.closeForSignOut();
    await directory.delete(recursive: true);
  });
  return () => uid;
}
