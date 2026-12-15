import 'dart:async';

import 'package:hive_flutter/hive_flutter.dart';

import 'package:numer_app/core/data/entities/class_plan_entity.dart';
import 'package:numer_app/core/data/entities/entities.dart';
import 'package:numer_app/core/data/entities/grade_entities.dart';
import 'package:numer_app/core/data/entities/habit_category_entity.dart';
import 'package:numer_app/core/data/sync/habit_remote.dart';

part 'local_database_class_plans.dart';
part 'local_database_grades.dart';
part 'local_database_habits.dart';

// singleton wrapper over the hive boxes, registers adapters and exposes crud helpers
class LocalDatabase {
  LocalDatabase._();

  static final LocalDatabase instance = LocalDatabase._();
  static const bootstrapMetaKey = 'bootstrap_version_v1';
  static const streakMetaKey = 'streak_snapshot_v1';

  bool _initialized = false;
  String? _currentUid;
  // completes once the last requested open settles, never with an error
  Future<void>? _openQueue;
  Future<void>? _closing;

  Box<LocalUserDoc>? _userBox;
  Box<LocalCourse>? _coursesBox;
  Box<LocalSession>? _sessionsBox;
  Box<LocalGoal>? _goalsBox;
  Box<SyncStateEntry>? _syncBox;
  Box<LocalConflict>? _conflictsBox;
  Box<dynamic>? _metaBox;

  Box<LocalSession>? _peerSessionsBox;
  Box<LocalCourse>? _peerCoursesBox;
  Box<LocalHabit>? _habitsBox;
  Box<LocalHabitHistory>? _habitHistoryBox;
  Box<LocalCourseGrade>? _courseGradesBox;
  Box<LocalSemester>? _semestersBox;
  Box<LocalHabitCategory>? _habitCategoriesBox;
  Box<LocalClassPlan>? _classPlansBox;

  Future<void> initCore() async {
    if (_initialized) return;
    await Hive.initFlutter();
    _registerAdapters();
    _initialized = true;
  }

  Future<void> openForUser(String uid) async {
    // opens run one after another, a later account must not close boxes still opening
    final previous = _openQueue;
    final settled = Completer<void>();
    _openQueue = settled.future;
    try {
      if (previous != null) await previous;
      await initCore();
      if (_currentUid == uid) return;
      await _open(uid);
    } finally {
      settled.complete();
      if (identical(_openQueue, settled.future)) _openQueue = null;
    }
  }

  Future<void> _open(String uid) async {
    await close();
    // open all boxes in parallel for faster startup
    final results = await Future.wait([
      Hive.openBox<LocalUserDoc>('${uid}_user'),
      Hive.openBox<LocalCourse>('${uid}_courses'),
      Hive.openBox<LocalSession>('${uid}_sessions'),
      Hive.openBox<LocalGoal>('${uid}_goals'),
      Hive.openBox<SyncStateEntry>('${uid}_sync'),
      Hive.openBox<LocalConflict>('${uid}_conflicts'),
      Hive.openBox('${uid}_meta'),
      Hive.openBox<LocalSession>('${uid}_peer_sessions'),
      Hive.openBox<LocalCourse>('${uid}_peer_courses'),
      Hive.openBox<LocalHabit>('${uid}_habits'),
      Hive.openBox<LocalHabitHistory>('${uid}_habit_history'),
      Hive.openBox<LocalCourseGrade>('${uid}_course_grades'),
      Hive.openBox<LocalSemester>('${uid}_semesters'),
      Hive.openBox<LocalHabitCategory>('${uid}_habit_categories'),
      Hive.openBox<LocalClassPlan>('${uid}_class_plans'),
    ]);

    _userBox = results[0] as Box<LocalUserDoc>;
    _coursesBox = results[1] as Box<LocalCourse>;
    _sessionsBox = results[2] as Box<LocalSession>;
    _goalsBox = results[3] as Box<LocalGoal>;
    _syncBox = results[4] as Box<SyncStateEntry>;
    _conflictsBox = results[5] as Box<LocalConflict>;
    _metaBox = results[6];
    _peerSessionsBox = results[7] as Box<LocalSession>;
    _peerCoursesBox = results[8] as Box<LocalCourse>;
    _habitsBox = results[9] as Box<LocalHabit>;
    _habitHistoryBox = results[10] as Box<LocalHabitHistory>;
    _courseGradesBox = results[11] as Box<LocalCourseGrade>;
    _semestersBox = results[12] as Box<LocalSemester>;
    _habitCategoriesBox = results[13] as Box<LocalHabitCategory>;
    _classPlansBox = results[14] as Box<LocalClassPlan>;
    await _rememberSynced();
    await _moveOldCategories(uid);
    // set only once every box is open, a failed open leaves no account behind
    _currentUid = uid;
  }

  // whoever opens next waits for the same close
  Future<void> close() =>
      _closing ??= _closeBoxes().whenComplete(() => _closing = null);

  Future<void> _closeBoxes() async {
    // nobody may take a box that is shutting for an open account
    _currentUid = null;
    final closing = Future.wait([
      _userBox?.close() ?? Future.value(),
      _coursesBox?.close() ?? Future.value(),
      _sessionsBox?.close() ?? Future.value(),
      _goalsBox?.close() ?? Future.value(),
      _syncBox?.close() ?? Future.value(),
      _conflictsBox?.close() ?? Future.value(),
      _metaBox?.close() ?? Future.value(),
      _peerSessionsBox?.close() ?? Future.value(),
      _peerCoursesBox?.close() ?? Future.value(),
      _habitsBox?.close() ?? Future.value(),
      _habitHistoryBox?.close() ?? Future.value(),
      _courseGradesBox?.close() ?? Future.value(),
      _semestersBox?.close() ?? Future.value(),
      _habitCategoriesBox?.close() ?? Future.value(),
      _classPlansBox?.close() ?? Future.value(),
    ]);
    // forgotten at once, a box that is still shutting throws when it is read
    _userBox = null;
    _coursesBox = null;
    _sessionsBox = null;
    _goalsBox = null;
    _syncBox = null;
    _conflictsBox = null;
    _metaBox = null;
    _peerSessionsBox = null;
    _peerCoursesBox = null;
    _habitsBox = null;
    _habitHistoryBox = null;
    _courseGradesBox = null;
    _semestersBox = null;
    _habitCategoriesBox = null;
    _classPlansBox = null;
    await closing;
  }

  String? get currentUid => _currentUid;

  LocalUserDoc ensureUserDoc() {
    final uid = _requireUid();
    final box = _userBox!;
    final existing = box.get(uid);
    if (existing != null) {
      return existing;
    }
    // clean and older than any remote doc, so the first pull wins over these defaults
    final created = LocalUserDoc(
      id: uid,
      uid: uid,
      updatedAtMs: 0,
      dirty: false,
    );
    box.put(uid, created);
    return created;
  }

  Iterable<LocalCourse> courses({bool includeDeleted = false}) {
    final values = _coursesBox?.values ?? const Iterable.empty();
    if (includeDeleted) return values;
    return values.where((c) => !c.deleted);
  }

  Iterable<LocalCourse> peerCourses(String targetUid) {
    final values = _peerCoursesBox?.values ?? const Iterable.empty();
    return values.where((c) => c.uid == targetUid && !c.deleted);
  }

  Iterable<LocalSession> sessions({bool includeDeleted = false}) {
    final values = _sessionsBox?.values ?? const Iterable.empty();
    if (includeDeleted) return values;
    return values.where((s) => !s.deleted);
  }

  Iterable<LocalSession> peerSessions(String targetUid) {
    final values = _peerSessionsBox?.values ?? const Iterable.empty();
    return values.where((s) => s.uid == targetUid && !s.deleted);
  }

  Iterable<LocalGoal> goals({bool includeDeleted = false}) {
    final values = _goalsBox?.values ?? const Iterable.empty();
    if (includeDeleted) return values;
    return values.where((g) => !g.deleted);
  }

  List<LocalCourse> dirtyCourses() =>
      (_coursesBox?.values ?? const Iterable<LocalCourse>.empty())
          .where((c) => c.dirty)
          .toList(growable: false);

  List<LocalSession> dirtySessions() =>
      (_sessionsBox?.values ?? const Iterable<LocalSession>.empty())
          .where((s) => s.dirty)
          .toList(growable: false);

  List<LocalGoal> dirtyGoals() =>
      (_goalsBox?.values ?? const Iterable<LocalGoal>.empty())
          .where((g) => g.dirty)
          .toList(growable: false);

  LocalUserDoc? get userDocOrNull =>
      (_userBox?.isOpen ?? false) ? _userBox?.get(_currentUid) : null;

  SyncStateEntry syncStateForKey(String key) {
    if (_syncBox == null || !_syncBox!.isOpen) {
      return SyncStateEntry(collection: key);
    }
    final box = _syncBox!;
    final existing = box.get(key);
    if (existing != null) return existing;
    final entry = SyncStateEntry(collection: key);
    box.put(key, entry);
    return entry;
  }

  List<LocalConflict> getConflicts() =>
      _conflictsBox?.values.toList(growable: false) ?? const [];

  Future<void> logConflict({
    required String collection,
    required String entityId,
    required int localUpdatedAtMs,
    required int remoteUpdatedAtMs,
    required bool resolvedWithRemote,
  }) async {
    final entry = LocalConflict(
      collection: collection,
      entityId: entityId,
      localUpdatedAtMs: localUpdatedAtMs,
      remoteUpdatedAtMs: remoteUpdatedAtMs,
      resolvedWithRemote: resolvedWithRemote,
      timestampMs: _now(),
    );
    await _conflictsBox?.put('${entry.timestampMs}_$entityId', entry);
  }

  Future<void> putCourse(LocalCourse course) async {
    await _coursesBox?.put(course.id, course);
  }

  LocalCourse? getCourseById(String id) => _coursesBox?.get(id);

  LocalSession? getSessionById(String id) => _sessionsBox?.get(id);

  LocalGoal? getGoalById(String id) => _goalsBox?.get(id);

  Future<void> putPeerCourse(LocalCourse course, String compositeKey) async {
    await _peerCoursesBox?.put(compositeKey, course);
  }

  Future<void> putSession(LocalSession session) async {
    await _sessionsBox?.put(session.id, session);
  }

  Future<void> putPeerSession(LocalSession session, String compositeKey) async {
    // stored under a composite key (e.g. userId_sessionId) to avoid collisions across peers
    await _peerSessionsBox?.put(compositeKey, session);
  }

  Future<void> putGoal(LocalGoal goal) async {
    await _goalsBox?.put(goal.id, goal);
  }

  Future<void> putUser(LocalUserDoc doc) async {
    await _userBox?.put(doc.id, doc);
  }

  Box<LocalCourse> get coursesBox =>
      _coursesBox ?? (throw StateError('User courses box not opened'));

  Future<void> putSyncState(SyncStateEntry entry) async {
    await _syncBox?.put(entry.collection, entry);
  }

  Future<void> clearAll() async {
    await Future.wait([
      _userBox?.clear() ?? Future.value(),
      _coursesBox?.clear() ?? Future.value(),
      _sessionsBox?.clear() ?? Future.value(),
      _goalsBox?.clear() ?? Future.value(),
      _syncBox?.clear() ?? Future.value(),
      _conflictsBox?.clear() ?? Future.value(),
      _metaBox?.clear() ?? Future.value(),
      _peerSessionsBox?.clear() ?? Future.value(),
      _peerCoursesBox?.clear() ?? Future.value(),
      _habitsBox?.clear() ?? Future.value(),
      _habitHistoryBox?.clear() ?? Future.value(),
      _courseGradesBox?.clear() ?? Future.value(),
      _semestersBox?.clear() ?? Future.value(),
      _habitCategoriesBox?.clear() ?? Future.value(),
      _classPlansBox?.clear() ?? Future.value(),
    ]);
  }

  Future<void> deleteBoxesForUser(String uid) async {
    await Hive.deleteBoxFromDisk('${uid}_user');
    await Hive.deleteBoxFromDisk('${uid}_courses');
    await Hive.deleteBoxFromDisk('${uid}_sessions');
    await Hive.deleteBoxFromDisk('${uid}_goals');
    await Hive.deleteBoxFromDisk('${uid}_sync');
    await Hive.deleteBoxFromDisk('${uid}_conflicts');
    await Hive.deleteBoxFromDisk('${uid}_meta');
    await Hive.deleteBoxFromDisk('${uid}_peer_sessions');
    await Hive.deleteBoxFromDisk('${uid}_peer_courses');
    await Hive.deleteBoxFromDisk('${uid}_habits');
    await Hive.deleteBoxFromDisk('${uid}_habit_history');
    await Hive.deleteBoxFromDisk('${uid}_course_grades');
    await Hive.deleteBoxFromDisk('${uid}_semesters');
    await Hive.deleteBoxFromDisk('${uid}_habit_categories');
    await Hive.deleteBoxFromDisk('${uid}_class_plans');
  }

  dynamic getMeta(String key) => _metaBox?.get(key);

  Future<void> putMeta(String key, dynamic value) async {
    if (value == null) {
      await _metaBox?.delete(key);
    } else {
      await _metaBox?.put(key, value);
    }
  }

  Future<void> clearMetaKey(String key) async {
    await _metaBox?.delete(key);
  }

  int _now() => DateTime.now().toUtc().millisecondsSinceEpoch;

  String _requireUid() {
    final uid = _currentUid;
    if (uid == null || uid.isEmpty) {
      throw StateError('LocalDatabase user not opened');
    }
    return uid;
  }

  void _registerAdapters() {
    if (!Hive.isAdapterRegistered(10)) {
      Hive
        ..registerAdapter(LocalUserDocAdapter())
        ..registerAdapter(LocalCourseAdapter())
        ..registerAdapter(LocalSessionAdapter())
        ..registerAdapter(LocalGoalAdapter())
        ..registerAdapter(SyncStateEntryAdapter())
        ..registerAdapter(LocalConflictAdapter())
        ..registerAdapter(LocalHabitAdapter())
        ..registerAdapter(LocalHabitHistoryAdapter())
        ..registerAdapter(LocalCourseGradeAdapter())
        ..registerAdapter(LocalAssignmentAdapter())
        ..registerAdapter(LocalSemesterAdapter())
        ..registerAdapter(LocalHabitCategoryAdapter())
        ..registerAdapter(LocalClassPlanAdapter());
    }
  }

  // the latest server time any pull has seen
  int latestPullMs() => (_syncBox?.values ?? const <SyncStateEntry>[]).fold(
    0,
    (latest, entry) => latest > entry.lastPullMs ? latest : entry.lastPullMs,
  );

  bool hasBootstrapCache() {
    final hasCoreBoxes =
        (_userBox?.isNotEmpty ?? false) ||
        (_coursesBox?.isNotEmpty ?? false) ||
        (_sessionsBox?.isNotEmpty ?? false) ||
        (_habitsBox?.isNotEmpty ?? false);
    final hasMeta = _metaBox?.isNotEmpty ?? false;
    final hasSyncState =
        _syncBox?.values.any((entry) => entry.lastPullMs > 0) ?? false;
    return hasCoreBoxes || hasMeta || hasSyncState;
  }
}
