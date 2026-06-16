import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/grade_storage.dart';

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

  final SharedPreferences _prefs;
  final AppState _state;
  final List<StreamSubscription<Object?>> _watching = [];

  String? _uid;
  GradesOverview _overview = GradesOverview.empty;
  List<Object?> _courses = const [];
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
    final written = target == null
        ? _prefs.remove(_targetKey(uid))
        : _prefs.setDouble(_targetKey(uid), target);
    _refresh();
    await written;
  }

  // null goes back to the newest semester
  Future<void> setCurrentSemester(String uid, String? semesterId) async {
    final written = semesterId == null
        ? _prefs.remove(_semesterKey(uid))
        : _prefs.setString(_semesterKey(uid), semesterId);
    _refresh();
    await written;
  }

  void _open(String uid) {
    _close();
    _uid = uid;
    _missed = false;
    for (final changes in GradeStorage.changes()) {
      _watching.add(changes.listen((_) => _schedule(), onDone: _close));
    }
    _courses = _courseFields();
    _overview = _read(uid);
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

  // the app state also ticks for timers, only a changed course matters here
  void _onAppState() {
    if (_uid == null) {
      if (!_missed || GradeStorage.openUid == null) return;
      _missed = false;
      notifyListeners();
      return;
    }
    final courses = _courseFields();
    if (listEquals(courses, _courses)) return;
    _courses = courses;
    _refresh();
  }

  List<Object?> _courseFields() => [
    for (final course in _state.courses)
      (course.id, course.name, course.credits),
  ];

  GradesOverview _read(String uid) => GradesOverview.of(
    _reader.read(_state.courses),
    chosenSemesterId: _prefs.getString(_semesterKey(uid)),
    target: target(uid),
  );

  @override
  void dispose() {
    _state.removeListener(_onAppState);
    _close();
    super.dispose();
  }
}
