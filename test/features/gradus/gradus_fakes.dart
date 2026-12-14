import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/features/courses/courses.dart';

import '../../support/module_fakes.dart';

export '../../support/module_fakes.dart' show FakeAuthController;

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

class FakeGradusState extends FakeAppState {
  List<Course> _courses = [];

  @override
  List<Course> get courses => _courses;

  @override
  set courses(List<Course> value) => _courses = value;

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
}
