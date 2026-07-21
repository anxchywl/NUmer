import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/course_storage.dart';
import 'package:numer_app/core/data/grade_storage.dart';

import 'grade_writer.dart';
import 'grades_overview.dart';
import 'hive_transcript_reader.dart';

// a pull writes many records at once and should redraw a widget once
const _batchWindow = Duration(milliseconds: 50);

const double _maximumGpa = 4;

// the grades of the open account, with the gpa target and semester it chose
class GradesStore extends ChangeNotifier {
  GradesStore(this._prefs, this._state) {
    _state.addListener(_onAppState);
  }

  static const _reader = HiveTranscriptReader(gradusScale);
  static const _writer = GradeWriter(_reader);

  final SharedPreferences _prefs;
  final AppState _state;
  final List<StreamSubscription<Object?>> _watching = [];

  String? _uid;
  GradesOverview _overview = GradesOverview.empty;
  Timer? _batch;

  // somebody asked before the storage of the account was open
  bool _missed = false;

  String _targetKey(String uid) => 'gpa_target_v1_$uid';
  String _semesterKey(String uid) => 'gpa_semester_v1_$uid';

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

  // null goes back to the newest semester
  Future<void> setCurrentSemester(String uid, String? semesterId) async {
    if (GradeStorage.openUid != uid) return;
    final written = semesterId == null
        ? _prefs.remove(_semesterKey(uid))
        : _prefs.setString(_semesterKey(uid), semesterId);
    _refresh();
    await written;
  }

  // every write answers whether it was kept, a refused one changes nothing
  Future<bool> saveWork(
    String uid,
    String courseId,
    CourseWork work, {
    required String newSemesterName,
    int? at,
  }) => _write(
    () => _writer.saveWork(
      _placeOf(uid, courseId, newSemesterName),
      work,
      at: at,
    ),
  );

  Future<bool> deleteWork(String uid, String courseId, String workId) =>
      _write(() => _writer.deleteWork(uid, courseId, workId));

  // null takes the letter away
  Future<bool> setLetter(
    String uid,
    String courseId,
    String? letter, {
    required String newSemesterName,
  }) => _write(
    () => _writer.setLetter(_placeOf(uid, courseId, newSemesterName), letter),
  );

  Future<bool> putInSemester(String uid, String courseId, String semesterId) =>
      _write(() => _writer.putInSemester(uid, courseId, semesterId));

  // the grades name a semester that has not reached this device, so writes are refused
  bool awaitsSemester(String uid, String courseId) =>
      _writer.awaitsSemester(uid, courseId);

  GradePlace _placeOf(String uid, String courseId, String newSemesterName) =>
      GradePlace(
        uid: uid,
        courseId: courseId,
        currentSemesterId: overview(uid).current?.id,
        newSemesterName: newSemesterName,
      );

  Future<bool> _write(Future<bool> Function() write) async {
    final kept = await write();
    if (kept) _refresh();
    return kept;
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
    return GradesOverview.of(
      _reader.read(courses),
      chosenSemesterId: _prefs.getString(_semesterKey(uid)),
      target: target(uid),
      colors: {for (final course in courses) course.id: course.colorValue},
    );
  }

  @override
  void dispose() {
    _state.removeListener(_onAppState);
    _close();
    super.dispose();
  }
}
