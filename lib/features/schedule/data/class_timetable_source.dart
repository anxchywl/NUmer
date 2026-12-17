import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

import 'class_timetable.dart';
import 'course_rules.dart';

abstract interface class ClassTimetableSource {
  // what is on the device, at once
  Future<ClassTimetable> saved();

  // null when there is nothing newer to get
  Future<ClassTimetable?> latest();

  // what the registrar asks for and who registers first
  Future<CourseRulebook> rules();
}

class FirestoreClassTimetable implements ClassTimetableSource {
  const FirestoreClassTimetable();

  static const _timetable = 'assets/schedule/classes.json';
  static const _rules = 'assets/schedule/requirements.json';

  @override
  Future<ClassTimetable> saved() async {
    final shipped = ClassTimetable.parse(
      await rootBundle.loadString(_timetable),
    );
    final cached = await _read(Source.cache);
    return cached != null && cached.checkedAt.isAfter(shipped.checkedAt)
        ? cached
        : shipped;
  }

  @override
  Future<ClassTimetable?> latest() => _read(Source.server);

  @override
  Future<CourseRulebook> rules() async =>
      CourseRulebook.parse(await rootBundle.loadString(_rules));

  Future<ClassTimetable?> _read(Source source) async {
    try {
      final doc = await FirebaseFirestore.instance
          .doc('classSchedule/current')
          .get(GetOptions(source: source));
      final data = doc.data();
      if (data == null) return null;
      return ClassTimetable.parse(
        data['data'] as String,
        checkedAt: (data['checkedAt'] as Timestamp).toDate(),
      );
    } on FirebaseException {
      // offline, not cached yet or not deployed, the copy at hand stays
      return null;
    } on FormatException {
      // written for a newer app
      return null;
    }
  }
}
