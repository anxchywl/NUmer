import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/storage.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/courses/courses.dart';

// opens a fresh store for u1 around every test
void useGradusStorage() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('gradus');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => directory.path,
        );
  });

  setUp(() => Storage.configureForUser('u1'));

  tearDown(() async {
    await Storage.closeForSignOut();
    await Storage.eraseUser('u1');
  });

  tearDownAll(() => directory.delete(recursive: true));
}

class FakeGradusState extends ChangeNotifier implements AppState {
  @override
  List<Course> courses = [];

  final List<Course> added = [];
  final List<Course> updated = [];
  bool failNextAdd = false;

  @override
  Future<void> addCourse(Course c) async {
    added.add(c);
    // the real state lists the course before it writes it
    courses = [...courses, c];
    if (failNextAdd) {
      failNextAdd = false;
      throw HiveError('write failed');
    }
    await Storage.saveCourses(courses);
  }

  @override
  Future<void> updateCourse(Course course) async {
    updated.add(course);
    courses = [for (final c in courses) c.id == course.id ? course : c];
    await Storage.saveCourses(courses);
  }

  @override
  String? get profileName => null;

  @override
  int? get profileAvatarIndex => null;

  @override
  int? get profileAvatarColorValue => null;

  @override
  Map<String, bool> get timerRunning => const {};

  @override
  Map<String, bool> get stopwatchRunning => const {};

  @override
  Map<String, bool> get pomodoroRunning => const {};

  @override
  Map<String, bool> get pomodoroPaused => const {};

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUser implements User {
  @override
  String get uid => 'u1';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeAuthController extends ChangeNotifier implements AuthController {
  @override
  User? get currentUser => _FakeUser();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
