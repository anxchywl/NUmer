import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/course_storage.dart';
import 'package:numer_app/core/data/grade_storage.dart';

import 'grades_overview.dart';
import 'hive_transcript_reader.dart';
import 'letter_writer.dart';
import 'semester_writer.dart';
import 'term.dart';

// a pull writes many records at once and should redraw a widget once
const _batchWindow = Duration(milliseconds: 50);

const double _maximumGpa = 4;

// the grades of the open account, with the gpa target it chose
class GradesStore extends ChangeNotifier {
  GradesStore(this._prefs, this._state) {
    _state.addListener(_onAppState);
  }

  static const _reader = HiveTranscriptReader(gradusScale);
  static const _writer = LetterWriter(_reader);

  final SharedPreferences _prefs;
  final AppState _state;
  final List<StreamSubscription<Object?>> _watching = [];

  String? _uid;
  GradesOverview _overview = GradesOverview.empty;
  Timer? _batch;

  // somebody asked before the storage of the account was open
  bool _missed = false;

  String _targetKey(String uid) => 'gpa_target_v1_$uid';

  GradesOverview overview(String uid) {
    if (uid.isEmpty || GradeStorage.openUid != uid) {
      _missed = true;
      return GradesOverview.empty;
    }
    if (_uid != uid) _open(uid);
    return _overview;
  }

  double? target(String uid) => _prefs.getDouble(_targetKey(uid));

  // null clears it
  Future<void> setTarget(String uid, double? target) async {
    if (target != null && !(target > 0 && target <= _maximumGpa)) {
      throw ArgumentError.value(target, 'target');
    }
    if (GradeStorage.openUid != uid) return;
    final written = target == null
        ? _prefs.remove(_targetKey(uid))
        : _prefs.setDouble(_targetKey(uid), target);
    _refresh();
    await written;
  }

  // null takes the letter away, a refused change writes nothing
  Future<LetterSaved> setLetter(
    String uid,
    String courseId,
    String? letter, {
    required String newSemesterName,
  }) async {
    final saved = await _writer.save(
      uid: uid,
      courseId: courseId,
      letter: letter,
      currentSemesterId: overview(uid).current?.id,
      newSemesterName: newSemesterName,
    );
    if (saved == LetterSaved.done) _refresh();
    return saved;
  }

  // null once another account is open
  Future<String?> addSemester(String uid, Term term, String name) async {
    if (GradeStorage.openUid != uid) return null;
    if (overview(uid).current case final current?) {
      await SemesterWriter.pin(
        _state.courses.map((course) => course.id),
        current.id,
      );
      if (GradeStorage.openUid != uid) return null;
    }
    final id = await SemesterWriter.add(term, name);
    _refresh();
    return id;
  }

  Future<void> placeCourse(
    String uid,
    String courseId,
    String semesterId,
  ) async {
    if (GradeStorage.openUid != uid) return;
    await SemesterWriter.pin([courseId], semesterId);
    _refresh();
  }

  // takes the courses of the semester with it
  Future<void> removeSemester(String uid, String semesterId) async {
    final before = overview(uid);
    final courses = [
      for (final course in _state.courses)
        if (before.isIn(semesterId, course.id)) course.id,
    ];
    for (final id in courses) {
      if (GradeStorage.openUid != uid) return;
      await _state.removeCourse(id);
    }
    if (GradeStorage.openUid != uid) return;
    await GradeStorage.deleteSemester(semesterId);
    _refresh();
  }

  void _open(String uid) {
    _close();
    for (final changes in GradeStorage.changes()) {
      _watching.add(changes.listen((_) => _schedule(), onDone: _close));
    }
    _overview = _read(uid);
    // last, a store that failed to open is tried again
    _uid = uid;
    _missed = false;
  }

  void _close() {
    _batch?.cancel();
    _batch = null;
    for (final subscription in _watching) {
      unawaited(subscription.cancel());
    }
    _watching.clear();
    // whoever showed this account asks again once its storage is open
    if (_uid != null) _missed = true;
    _uid = null;
    _overview = GradesOverview.empty;
  }

  void _schedule() => _batch ??= Timer(_batchWindow, () {
    _batch = null;
    _refresh();
  });

  void _refresh() {
    final uid = _uid;
    if (uid == null || GradeStorage.openUid != uid) return;
    final next = _read(uid);
    if (next == _overview) return;
    _overview = next;
    notifyListeners();
  }

  // the app state speaks up once the storage of an account is open
  void _onAppState() {
    if (_uid != null || !_missed || GradeStorage.openUid == null) return;
    _missed = false;
    notifyListeners();
  }

  GradesOverview _read(String uid) {
    // not from the app state, which is empty while it reloads
    final courses = CourseStorage.storedCourses();
    final ids = {for (final course in courses) course.id};
    return GradesOverview.of(
      _reader.read(courses),
      target: target(uid),
      colors: {for (final course in courses) course.id: course.colorValue},
      semesterIds: {
        for (final record in GradeStorage.courseGrades())
          if (ids.contains(record.id)) record.id: record.semesterId,
      },
    );
  }

  @override
  void dispose() {
    _state.removeListener(_onAppState);
    _close();
    super.dispose();
  }
}
