import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

import 'package:numer_app/core/data/active_session_write.dart';
import 'package:numer_app/core/data/entities.dart';
import 'package:numer_app/core/data/grade_entities.dart';
import 'package:numer_app/core/data/habit_sync.dart';
import 'package:numer_app/core/data/local_database.dart';
import 'package:numer_app/core/data/study_sync.dart';
import 'package:numer_app/core/data/sync_batches.dart';
import 'package:numer_app/core/data/sync_schedule.dart';
import 'package:numer_app/core/data/user_sync.dart';
import 'package:numer_app/core/observability/crash_reporter.dart';
import 'package:numer_app/core/startup_metrics.dart';

enum SyncStatus { offline, syncing, upToDate }

// keeps hive and firestore in sync, pushes dirty local records and pulls remote changes
class SyncService extends ChangeNotifier {
  SyncService({
    FirebaseFirestore? firestore,
    Connectivity? connectivity,
    LocalDatabase? database,
    int? appBuild,
    CrashReporter? crashReporter,
  }) : _appBuild = appBuild,
       _crash = crashReporter ?? NoopCrashReporter(),
       _firestore = firestore ?? FirebaseFirestore.instance,
       _connectivity = connectivity ?? Connectivity(),
       _db = database ?? LocalDatabase.instance;

  final FirebaseFirestore _firestore;
  final Connectivity _connectivity;
  final LocalDatabase _db;
  final int? _appBuild;
  final CrashReporter _crash;
  final _unacked = UnackedWrites();
  final SyncSchedule _schedule = const SyncSchedule();

  SyncStatus _status = SyncStatus.offline;
  SyncStatus get status => _status;
  bool get hasPulledUser => _hasPulledUser;
  String? get uid => _uid;

  String? _uid;
  String? _deviceId;
  bool _online = false;
  bool _bootstrapping = false;
  bool _hasPulledUser = false;
  bool _isRunning = false;
  bool _isSyncing = false;
  bool _claimed = false;
  _FollowUp? _followUp;
  int _generation = 0;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _activeSessionSub;
  Future<void> Function()? _onForcedLogout;
  Future<void> Function()? onBeforeStop;
  final List<Future<void> Function()> _afterPullListeners = [];

  DateTime? lastPush;
  DateTime? lastPull;
  String? lastError;

  static const _userStateKey = 'user';
  static const _coursesStateKey = 'courses';
  static const _courseGradesStateKey = 'courseGrades';
  static const _semestersStateKey = 'semesters';
  static const _sessionsStateKey = 'sessions';
  static const _goalsStateKey = 'goals';
  static const _habitsStateKey = 'habits';
  static const _beforeStopTimeout = Duration(seconds: 5);

  Future<void> start({
    required String uid,
    required String deviceId,
    Future<void> Function()? onForcedLogout,
    bool bootstrap = false,
  }) async {
    if (_isRunning && _uid == uid && _deviceId == deviceId) {
      _onForcedLogout = onForcedLogout;
      return;
    }

    await stop();

    _uid = uid;
    _deviceId = deviceId;
    _onForcedLogout = onForcedLogout;
    _bootstrapping = bootstrap;
    _hasPulledUser = false;

    await _db.openForUser(uid);

    _isRunning = true;

    await _checkConnectivity();
    // reflect initial connectivity for the ui, refined again during sync
    if (_online) {
      _setStatus(_isSyncing ? SyncStatus.syncing : SyncStatus.upToDate);
    } else {
      _setStatus(SyncStatus.offline);
    }

    _connectivitySub = _connectivity.onConnectivityChanged.listen((
      List<ConnectivityResult> results,
    ) {
      final nowOnline = _computeOnlineStatus(results);
      final becameOnline = !_online && nowOnline;
      _online = nowOnline;
      if (!_online) {
        _setStatus(SyncStatus.offline);
        return;
      }
      if (becameOnline) {
        _claimOnce();
        // only a first login pulls everything, edits made offline go out first
        unawaited(
          syncNow(
            full: _bootstrapping,
            startup: _bootstrapping || !_hasPulledUser,
          ),
        );
      } else if (_status == SyncStatus.offline && !_isSyncing) {
        _setStatus(SyncStatus.upToDate);
      }
    });

    if (_online) _claimOnce();

    if (_online) {
      if (bootstrap) {
        // new device or first login, block until the minimal data is fetched
        await syncNow(full: true, startup: true);
      } else {
        // pull early so edits on a stale cache dont overwrite newer remote records
        unawaited(syncNow(startup: true));
      }
    } else {
      _setStatus(SyncStatus.offline);
    }
  }

  Future<void> stop() async {
    final generation = _generation;
    final beforeStop = onBeforeStop;
    if (_isRunning && beforeStop != null) {
      // local saves come first, a server that never answers must not hold up sign-out
      try {
        await beforeStop().timeout(_beforeStopTimeout);
      } on TimeoutException catch (error, stack) {
        _crash.recordError(error, stack);
      }
    }
    // a start or stop that ran meanwhile owns the service now
    if (generation != _generation) return;
    _status = SyncStatus.offline;
    _bootstrapping = false;
    _hasPulledUser = false;
    _isRunning = false;
    _isSyncing = false;
    _claimed = false;
    _unacked.clear();
    _generation++;
    _followUp?.done.complete();
    _followUp = null;
    await _connectivitySub?.cancel();
    await _activeSessionSub?.cancel();
    _connectivitySub = null;
    _activeSessionSub = null;
    _uid = null;
    _deviceId = null;
    lastPull = null;
    lastPush = null;
    lastError = null;
    notifyListeners();
  }

  Future<void> syncNow({
    bool full = false,
    bool startup = false,
    bool force = false,
  }) {
    if (_isBusy) {
      return _defer(pull: true, full: full, startup: startup, force: force);
    }
    return _runGuarded(
      () async {
        final generation = _generation;
        if (startup) {
          StartupMetrics.markSyncStart(bootstrap: full);
        }
        await pushDirty();
        _ensureCurrent(generation);
        final shouldPull = _schedule.shouldPull(
          nowMs: _now(),
          lastPullMs: lastPull?.millisecondsSinceEpoch,
          force: force || full,
        );
        final readCount = shouldPull ? await pullSince(full: full) : 0;
        if (startup) {
          StartupMetrics.markSyncComplete(readCount: readCount);
        }
      },
      onError: () {
        if (startup) {
          StartupMetrics.markSyncComplete(readCount: 0);
        }
      },
    );
  }

  Future<void> pushNow() {
    if (_isBusy) return _defer();
    return _runGuarded(pushDirty);
  }

  bool get _isBusy => _isRunning && _online && _isSyncing;

  // the running sync may have already collected its dirty records, so run again after it
  Future<void> _defer({
    bool pull = false,
    bool full = false,
    bool startup = false,
    bool force = false,
  }) {
    final next = _followUp ??= _FollowUp();
    next.pull |= pull;
    next.full |= full;
    next.startup |= startup;
    next.force |= force;
    return next.done.future;
  }

  void _release() {
    _isSyncing = false;
    final next = _followUp;
    if (next == null) return;
    _followUp = null;
    next.done.complete(
      next.pull
          ? syncNow(full: next.full, startup: next.startup, force: next.force)
          : pushNow(),
    );
  }

  Future<void> _runGuarded(
    Future<void> Function() body, {
    VoidCallback? onError,
  }) async {
    if (!_isRunning || _isSyncing || !_online || _uid == null) {
      return;
    }
    final generation = _generation;
    _isSyncing = true;
    _setStatus(SyncStatus.syncing);
    lastError = null;
    try {
      await body();
      if (generation != _generation) return;
      _setStatus(SyncStatus.upToDate);
    } on _StaleRun {
      return;
    } catch (err, stack) {
      if (generation != _generation) return;
      onError?.call();
      if (kDebugMode) {
        print('Sync failed: $err\n$stack');
      }
      lastError = err.toString();
      _setStatus(SyncStatus.offline);
    } finally {
      // a run that outlived stop() must not release the next session's lock
      if (generation == _generation) _release();
    }
  }

  Future<void> pushDirty() async {
    final uid = _uid;
    if (uid == null) return;

    // only set status when not already inside a larger sync
    final rootCall = !_isSyncing;
    final generation = _generation;
    // a run that outlived stop must not touch the boxes or the status of the next run
    bool stale() => generation != _generation || _db.currentUid != uid;
    if (rootCall) {
      _isSyncing = true;
      _setStatus(SyncStatus.syncing);
    }

    try {
      final userDoc = _db.userDocOrNull;

      if (userDoc != null && userDoc.dirty) {
        // on a fresh device with no cached profile, dont overwrite remote fields with local defaults until the remote user is pulled
        if (!(_bootstrapping && !_hasPulledUser)) {
          await _pushUser(uid, userDoc, generation);
          if (stale()) return;
        }
      }

      Future<void> pushChunk<T extends SyncEntity>(
        List<T> items,
        Future<void> Function(WriteBatch batch, T item) writer,
      ) async {
        if (stale()) return;
        await pushInBatches(
          _firestore,
          items,
          writer,
          unacked: _unacked,
          isStale: stale,
        );
      }

      if (stale()) return;
      final dirtyCourses = _db.dirtyCourses();
      await pushChunk<LocalCourse>(dirtyCourses, (batch, course) async {
        final ref = _firestore
            .collection('users')
            .doc(uid)
            .collection('courses')
            .doc(course.id);
        batch.set(ref, courseToRemote(course), SetOptions(merge: true));
        course.dirty = false;
        course.updatedAtMs = _now();
      });

      if (stale()) return;
      final dirtySessions = _db.dirtySessions();
      await pushChunk<LocalSession>(dirtySessions, (batch, session) async {
        final ref = _firestore
            .collection('users')
            .doc(uid)
            .collection('sessions')
            .doc(session.id);
        batch.set(ref, _sessionToRemote(session), SetOptions(merge: true));
        session.dirty = false;
        session.updatedAtMs = _now();
      });

      if (stale()) return;
      final dirtyGoals = _db.dirtyGoals();
      await pushChunk<LocalGoal>(dirtyGoals, (batch, goal) async {
        final ref = _firestore
            .collection('users')
            .doc(uid)
            .collection('goals')
            .doc(goal.id);
        if (goal.deleted) {
          batch.delete(ref);
        } else {
          batch.set(ref, _goalToRemote(goal), SetOptions(merge: true));
        }
        goal.dirty = false;
        goal.updatedAtMs = _now();
      });

      if (stale()) return;
      final dirtyGrades = _db.dirtyCourseGrades();
      await pushChunk<LocalCourseGrade>(dirtyGrades, (batch, grade) async {
        final ref = _firestore
            .collection('users')
            .doc(uid)
            .collection('courseGrades')
            .doc(grade.id);
        batch.set(ref, courseGradeToRemote(grade), SetOptions(merge: true));
        grade.dirty = false;
        grade.updatedAtMs = _now();
      });

      if (stale()) return;
      final dirtySemesters = _db.dirtySemesters();
      await pushChunk<LocalSemester>(dirtySemesters, (batch, semester) async {
        final ref = _firestore
            .collection('users')
            .doc(uid)
            .collection('semesters')
            .doc(semester.id);
        batch.set(ref, semesterToRemote(semester), SetOptions(merge: true));
        semester.dirty = false;
        semester.updatedAtMs = _now();
      });

      if (stale()) return;
      await Future.wait([
        for (final c in dirtyCourses) c.save(),
        for (final g in dirtyGrades) g.save(),
        for (final s in dirtySemesters) s.save(),
        // a deletion still waiting for the server stays as a dirty tombstone
        for (final s in dirtySessions)
          s.deleted && !s.dirty ? s.delete() : s.save(),
        for (final g in dirtyGoals) g.save(),
        if (userDoc != null && userDoc.dirty == false) userDoc.save(),
      ]);
      if (stale()) return;

      final dirtyHabits = _db.dirtyHabits();
      await pushChunk<LocalHabit>(dirtyHabits, (batch, habit) async {
        final ref = _firestore
            .collection('users')
            .doc(uid)
            .collection('habits')
            .doc(habit.id);
        if (habit.deleted) {
          batch.delete(ref);
        } else {
          if (habit.resetPending) {
            await deleteRemoteHabitHistory(_firestore, uid, habit.id);
            habit.resetPending = false;
          }
          batch.set(ref, habitToRemote(habit), SetOptions(merge: true));
        }
        habit.dirty = false;
        habit.updatedAtMs = _now();
      });

      if (stale()) return;
      await Future.wait([for (final h in dirtyHabits) _db.putHabit(h)]);
      if (stale()) return;

      final dirtyHistory = _db.dirtyHabitHistory();
      await pushChunk<LocalHabitHistory>(dirtyHistory, (batch, history) async {
        final ref = _firestore
            .collection('users')
            .doc(uid)
            .collection('habits')
            .doc(history.habitId)
            .collection('history')
            .doc(history.dateKey);

        final payload = {
          'ts': Timestamp.fromMillisecondsSinceEpoch(history.completedAtMs),
          'updatedAt': FieldValue.serverTimestamp(),
          'v': history.value,
          'm': history.manualValue,
          'ver': history.version, // version for optimistic locking
          'deleted': history.deleted,
        };

        batch.set(ref, payload, SetOptions(merge: true));
        history.dirty = false;
        history.updatedAtMs = _now();
      });

      if (stale()) return;
      await Future.wait([for (final h in dirtyHistory) _db.putHabitHistory(h)]);
      if (stale()) return;

      final historyState = _db.syncStateForKey(_habitHistoryStateKey);
      historyState.lastPushMs = _now();
      await _db.putSyncState(historyState);
      if (stale()) return;

      final state = _db.syncStateForKey(_coursesStateKey);
      state.lastPushMs = _now();
      await _db.putSyncState(state);
      lastPush = DateTime.now();

      if (rootCall) {
        _setStatus(SyncStatus.upToDate);
      }
    } on _StaleRun {
      return;
    } catch (err) {
      if (rootCall && !stale()) {
        lastError = err.toString();
        _setStatus(SyncStatus.offline);
      }
      rethrow;
    } finally {
      if (rootCall && generation == _generation) _release();
    }
  }

  Future<int> pullSince({bool full = false}) async {
    final uid = _uid;
    if (uid == null) return 0;
    final generation = _generation;
    var readCount = 0;
    readCount += await _pullUser(generation, full: full);
    readCount += await _pullCollection(
      generation,
      collection: 'courses',
      stateKey: _coursesStateKey,
      mapper: (doc) =>
          applyRemoteCourse(_db, uid: uid, id: doc.id, data: doc.data()),
      full: full,
      limit: 250,
    );
    readCount += await _pullCollection(
      generation,
      collection: 'courseGrades',
      stateKey: _courseGradesStateKey,
      mapper: (doc) =>
          applyRemoteCourseGrade(_db, uid: uid, id: doc.id, data: doc.data()),
      full: full,
      limit: 250,
    );
    readCount += await _pullCollection(
      generation,
      collection: 'semesters',
      stateKey: _semestersStateKey,
      mapper: (doc) =>
          applyRemoteSemester(_db, uid: uid, id: doc.id, data: doc.data()),
      full: full,
      limit: 200,
    );
    readCount += await _pullCollection(
      generation,
      collection: 'sessions',
      stateKey: _sessionsStateKey,
      mapper: (doc) => _applyRemoteSession(uid, doc),
      full: full,
      limit: 200,
    );
    readCount += await _pullCollection(
      generation,
      collection: 'goals',
      stateKey: _goalsStateKey,
      mapper: (doc) => _applyRemoteGoal(uid, doc),
      full: full,
      limit: 200,
    );
    readCount += await _pullCollection(
      generation,
      collection: 'habits',
      stateKey: _habitsStateKey,
      mapper: (doc) => _applyRemoteHabit(uid, doc),
      full: full,
      limit: 200,
    );
    readCount += await _pullHabitHistory(generation, uid, full: full);
    _ensureCurrent(generation);
    lastPull = DateTime.now();
    await _notifyAfterPullListeners();
    return readCount;
  }

  // stale once sync restarted, or once another account's boxes were opened under it
  void _ensureCurrent(int generation) {
    if (generation != _generation || _db.currentUid != _uid) {
      throw const _StaleRun();
    }
  }

  Future<void> _checkConnectivity() async {
    final value = await _connectivity.checkConnectivity();
    _online = _computeOnlineStatus(value);
  }

  void _setStatus(SyncStatus status) {
    if (_status == status) return;
    _status = status;
    notifyListeners();
  }

  Future<bool> updateActiveSession({
    required bool isStudying,
    String? courseId,
    String? kind,
    DateTime? start,
    DateTime? expectedEnd,
  }) async {
    if (_uid == null || _deviceId == null) return false;
    return writeActiveSession(
      _firestore.collection('users').doc(_uid),
      deviceId: _deviceId!,
      isStudying: isStudying,
      courseId: courseId,
      kind: kind,
      start: start,
      expectedEnd: expectedEnd,
    );
  }

  Future<void> _sendHeartbeat() async {
    if (_uid == null || _deviceId == null) return;
    final docRef = _firestore.collection('users').doc(_uid);
    // called on app start, just claims the device, active-session restore happens in appstate
    await docRef.set({
      'activeSession': {
        'deviceId': _deviceId,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      if (_appBuild != null) 'appBuild': _appBuild,
    }, SetOptions(merge: true));
  }

  Future<void> _claimSession() async {
    if (_uid == null || _deviceId == null) return;
    await _sendHeartbeat();
  }

  // listening before the claim would read the old claim and sign this device out
  void _claimOnce() {
    if (_claimed) return;
    _claimed = true;
    // fire-and-forget, the heartbeat must not block startup
    unawaited(_claimSession());
    // a bootstrap starts the listener after it pulls the user
    if (!_bootstrapping) _listenActiveSession();
  }

  void _listenActiveSession() {
    if (_uid == null || _deviceId == null || _activeSessionSub != null) return;
    _activeSessionSub = _firestore
        .collection('users')
        .doc(_uid)
        .snapshots()
        .listen((snapshot) async {
          final data = snapshot.data();
          if (data == null) return;
          final active = data['activeSession'];
          if (active is Map && active['deviceId'] is String) {
            final currentDevice = active['deviceId'] as String;
            if (currentDevice.isNotEmpty && currentDevice != _deviceId) {
              if (_onForcedLogout != null) {
                await _onForcedLogout!.call();
              }
            }
          }
        });
  }

  Future<void> _pushUser(String uid, LocalUserDoc doc, int generation) async {
    // an unanswered write of this same version would only wait 30 s again
    final key = 'user:$uid';
    if (_unacked.isKeyPending(key, doc.updatedAtMs)) return;
    final ref = _firestore.collection('users').doc(uid);
    final replacesImage = _db.getMeta(avatarReplacesImageMetaKey) == true;
    final sent = doc.updatedAtMs;
    final write = ref.set(
      userToRemote(doc, replacesImage: replacesImage),
      SetOptions(merge: true),
    );
    _unacked.track({key: doc.updatedAtMs}, write);
    await write.timeout(syncAckTimeout);
    _ensureCurrent(generation);
    // an edit made while the write was in flight is newer and stays dirty for the next push
    if (doc.updatedAtMs != sent) return;
    if (replacesImage) await _db.clearMetaKey(avatarReplacesImageMetaKey);
    doc.dirty = false;
    doc.updatedAtMs = _now();
    await doc.save();
    final state = _db.syncStateForKey(_userStateKey);
    state.lastPushMs = doc.updatedAtMs;
    await _db.putSyncState(state);
  }

  Future<int> _pullUser(int generation, {bool full = false}) async {
    if (_uid == null) return 0;
    var reads = 0;
    final ref = _firestore.collection('users').doc(_uid);
    final snapshot = await ref.get(GetOptions(source: Source.server));
    _ensureCurrent(generation);
    _hasPulledUser = true;
    if (snapshot.exists) reads++;
    final data = snapshot.data();
    if (data == null) return reads;
    final updatedAt = timestampToMs(data['updatedAt']);
    final local = _db.ensureUserDoc();
    final state = _db.syncStateForKey(_userStateKey);
    final preferRemote = _bootstrapping || !_db.hasBootstrapCache();
    final resolvedUpdatedAt = updatedAt > 0 ? updatedAt : _now();

    if (!preferRemote) {
      if (!full && updatedAt <= local.updatedAtMs && !local.dirty) {
        state.lastPullMs = max(state.lastPullMs, updatedAt);
        await _db.putSyncState(state);
        return reads;
      }
      if (local.dirty && updatedAt <= local.updatedAtMs) {
        return reads;
      }
      if (local.dirty && updatedAt > local.updatedAtMs) {
        // local has unpushed changes, keep them, they go out on the next sync cycle
        await _db.logConflict(
          collection: 'users',
          entityId: local.id,
          localUpdatedAtMs: local.updatedAtMs,
          remoteUpdatedAtMs: updatedAt,
          resolvedWithRemote: false, // local wins to preserve settings
        );
        return reads;
      }
    }

    await seedUserMeta(_db, data, overwrite: _bootstrapping);
    applyRemoteUserFields(local, data, updatedAtMs: resolvedUpdatedAt);
    final remoteBootstrapVersion = (data['bootstrapVersion'] as num?)?.toInt();
    if (remoteBootstrapVersion != null) {
      local.bootstrapVersion = remoteBootstrapVersion;
    }
    await local.save();
    state.lastPullMs = max(state.lastPullMs, resolvedUpdatedAt);
    await _db.putSyncState(state);
    if (_bootstrapping) {
      _bootstrapping = false;
      // start listening for session conflicts now that bootstrap is done
      _listenActiveSession();
    }
    return reads;
  }

  Future<int> _pullCollection(
    int generation, {
    required String collection,
    required String stateKey,
    required Future<void> Function(
      QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
    )
    mapper,
    required bool full,
    int limit = 200,
  }) async {
    if (_uid == null) return 0;
    final state = _db.syncStateForKey(stateKey);
    var cursor = full ? 0 : state.lastPullMs;

    Query<Map<String, dynamic>> baseQuery = _firestore
        .collection('users')
        .doc(_uid)
        .collection(collection);

    if (cursor > 0) {
      baseQuery = baseQuery.where(
        'updatedAt',
        isGreaterThan: Timestamp.fromMillisecondsSinceEpoch(cursor),
      );
    }
    baseQuery = baseQuery.orderBy('updatedAt');

    Query<Map<String, dynamic>> pageQuery = baseQuery;
    var maxSeen = cursor;
    var readCount = 0;

    while (true) {
      final snapshot = await pageQuery
          .limit(limit)
          .get(GetOptions(source: Source.server));
      // a page that lands after an account switch belongs to the old account
      _ensureCurrent(generation);
      if (snapshot.docs.isEmpty) {
        break;
      }
      readCount += snapshot.docs.length;
      for (final doc in snapshot.docs) {
        await mapper(doc);
        _ensureCurrent(generation);
        maxSeen = max(maxSeen, timestampToMs(doc.data()['updatedAt']));
      }
      if (snapshot.docs.length < limit) {
        break;
      }
      final lastDoc = snapshot.docs.last;
      pageQuery = baseQuery.startAfterDocument(lastDoc);
    }

    state.lastPullMs = max(state.lastPullMs, maxSeen);
    await _db.putSyncState(state);
    return readCount;
  }

  Future<void> _applyRemoteSession(
    String uid,
    QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
  ) async {
    final data = snapshot.data();
    final updatedAt = timestampToMs(data['updatedAt']);
    var session = _db.getSessionById(snapshot.id);

    if (!snapshot.exists) {
      if (session != null && !session.deleted) {
        session.deleted = true;
        session.dirty = false;
        session.updatedAtMs = updatedAt;
        await session.save();
      }
      return;
    }

    final startUtc = timestampToMs(data['startUtc']);
    final endUtc = timestampToMs(data['endUtc']);
    if (session == null) {
      session = LocalSession(
        id: snapshot.id,
        uid: uid,
        courseId: data['courseId'] as String? ?? '',
        startUtcMs: startUtc,
        endUtcMs: endUtc,
        seconds: (data['seconds'] as num?)?.toInt() ?? 0,
        kind: data['kind'] as String?,
        notes: data['notes'] as String?,
        createdAtMs: timestampToMs(data['createdAt']),
        updatedAtMs: updatedAt,
        dirty: false,
        deleted: data['deleted'] == true,
      );
      await _db.putSession(session);
      return;
    }

    if (session.dirty && updatedAt <= session.updatedAtMs) {
      return;
    }

    if (session.dirty && updatedAt > session.updatedAtMs) {
      await _db.logConflict(
        collection: 'sessions',
        entityId: session.id,
        localUpdatedAtMs: session.updatedAtMs,
        remoteUpdatedAtMs: updatedAt,
        resolvedWithRemote: true,
      );
    }

    session
      ..courseId = data['courseId'] as String? ?? session.courseId
      ..startUtcMs = startUtc
      ..endUtcMs = endUtc
      ..seconds = (data['seconds'] as num?)?.toInt() ?? session.seconds
      ..kind = data['kind'] as String?
      ..notes = data['notes'] as String?
      ..deleted = data['deleted'] == true
      ..updatedAtMs = updatedAt
      ..dirty = false;
    await session.save();
  }

  Future<void> _applyRemoteGoal(
    String uid,
    QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
  ) async {
    final data = snapshot.data();
    final updatedAt = timestampToMs(data['updatedAt']);
    var goal = _db.getGoalById(snapshot.id);
    if (goal == null) {
      goal = LocalGoal(
        id: snapshot.id,
        uid: uid,
        hours: (data['hours'] as num?)?.toDouble(),
        updatedAtMs: updatedAt,
        dirty: false,
        deleted: data['deleted'] == true,
      );
      await _db.putGoal(goal);
    } else {
      if (goal.dirty && updatedAt <= goal.updatedAtMs) {
        return;
      }
      if (goal.dirty && updatedAt > goal.updatedAtMs) {
        await _db.logConflict(
          collection: 'goals',
          entityId: goal.id,
          localUpdatedAtMs: goal.updatedAtMs,
          remoteUpdatedAtMs: updatedAt,
          resolvedWithRemote: true,
        );
      }
      goal
        ..hours = (data['hours'] as num?)?.toDouble()
        ..deleted = data['deleted'] == true
        ..updatedAtMs = updatedAt
        ..dirty = false;
      await goal.save();
    }

    final course = _db.getCourseById(snapshot.id);
    if (course != null) {
      course.goalHours = goal.hours;
      await course.save();
    }
  }

  Future<void> _applyRemoteHabit(
    String uid,
    QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
  ) async {
    final data = snapshot.data();
    final updatedAt = timestampToMs(data['updatedAt']);
    var habit = _db.getHabitById(snapshot.id);
    final resetAtMs = timestampToMs(data['rs'] ?? data['latestResetAt']);
    final localResetAtMs = habit?.resetAtMs ?? 0;

    final statsMap =
        (data['st'] ?? data['stats'] ?? {}) as Map<String, dynamic>;
    final totalCompletions =
        ((statsMap['tc'] ?? statsMap['totalCompletions']) as num?)?.toInt() ??
        0;
    final currentStreak =
        ((statsMap['cs'] ?? statsMap['currentStreak']) as num?)?.toInt() ?? 0;
    final longestStreak =
        ((statsMap['ls'] ?? statsMap['longestStreak']) as num?)?.toInt() ?? 0;

    // parse last7 into a json string
    final last7Raw = data['l7'] ?? data['last7'] ?? {};
    final last7Json = last7Raw is Map ? jsonEncode(last7Raw) : '{}';

    int startDateMs = DateTime.now().millisecondsSinceEpoch;
    if (data['sd'] is Timestamp) {
      startDateMs = (data['sd'] as Timestamp).toDate().millisecondsSinceEpoch;
    } else if (data['startDate'] is Timestamp) {
      startDateMs = (data['startDate'] as Timestamp)
          .toDate()
          .millisecondsSinceEpoch;
    }

    int? endDateMs;
    if (data['ed'] is Timestamp) {
      endDateMs = (data['ed'] as Timestamp).toDate().millisecondsSinceEpoch;
    } else if (data['endDate'] is Timestamp) {
      endDateMs = (data['endDate'] as Timestamp)
          .toDate()
          .millisecondsSinceEpoch;
    }

    int createdAtMs = DateTime.now().millisecondsSinceEpoch;
    if (data['cr'] is Timestamp) {
      createdAtMs = (data['cr'] as Timestamp).toDate().millisecondsSinceEpoch;
    } else if (data['createdAt'] is Timestamp) {
      createdAtMs = (data['createdAt'] as Timestamp)
          .toDate()
          .millisecondsSinceEpoch;
    }

    final weekDaysRaw = data['wd'] ?? data['weekDays'] ?? [];
    final weekDays = (weekDaysRaw as List)
        .map((e) => (e as num).toInt())
        .toList();

    // parse connected course ids
    final ccRaw = data['cc'] ?? data['connectedCourseIds'] ?? [];
    final connectedCourseIds = (ccRaw as List)
        .map((e) => e.toString())
        .toList();

    if (habit == null) {
      habit = LocalHabit(
        id: snapshot.id,
        uid: uid,
        updatedAtMs: updatedAt,
        name: (data['n'] ?? data['name'] ?? 'Unnamed') as String,
        colorValue:
            ((data['cl'] ?? data['color']) as num?)?.toInt() ?? 0xFF000000,
        iconCodePoint:
            ((data['ic'] ?? data['iconCodePoint']) as num?)?.toInt() ?? 0xe156,
        iconFamily: data['if'] as String? ?? data['iconFamily'] as String?,
        iconPackage: data['ip'] as String? ?? data['iconPackage'] as String?,
        category: (data['ca'] ?? data['category'] ?? 'Other') as String,
        typeIndex: (data['t'] as num?)?.toInt() ?? 0,
        targetValue: (data['tv'] as num?)?.toDouble() ?? 1.0,
        unit: data['u'] as String? ?? data['unit'] as String?,
        comparatorIndex: (data['co'] as num?)?.toInt() ?? 0,
        frequencyTypeIndex: (data['fq'] as num?)?.toInt() ?? 1,
        weekDays: weekDays,
        intervalDays: (data['iv'] as num?)?.toInt() ?? 1,
        frequencyPeriodIndex: (data['fp'] as num?)?.toInt(),
        frequencyGoal: (data['fg'] as num?)?.toInt(),
        startDateMs: startDateMs,
        endDateMs: endDateMs,
        totalCompletions: totalCompletions,
        currentStreak: currentStreak,
        longestStreak: longestStreak,
        sortOrder: (data['so'] as num?)?.toInt() ?? 0,
        last7Json: last7Json,
        archived: data['ar'] == true || data['archived'] == true,
        createdAtMs: createdAtMs,
        connectedCourseIds: connectedCourseIds,
        resetAtMs: resetAtMs > 0 ? resetAtMs : null,
        dirty: false,
        deleted: data['deleted'] == true,
      );
      await _db.putHabit(habit);
      return;
    }

    if (resetAtMs > 0 && resetAtMs > localResetAtMs) {
      await _clearLocalHabitProgressForReset(habit, resetAtMs);
    }

    // skip when local is dirty or newer than the incoming remote
    if (habit.dirty || habit.updatedAtMs > updatedAt) {
      return;
    }

    habit
      ..name = (data['n'] ?? data['name'] ?? habit.name) as String
      ..colorValue =
          ((data['cl'] ?? data['color']) as num?)?.toInt() ?? habit.colorValue
      ..iconCodePoint =
          ((data['ic'] ?? data['iconCodePoint']) as num?)?.toInt() ??
          habit.iconCodePoint
      ..iconFamily = data['if'] as String? ?? data['iconFamily'] as String?
      ..iconPackage = data['ip'] as String? ?? data['iconPackage'] as String?
      ..category = (data['ca'] ?? data['category'] ?? habit.category) as String
      ..typeIndex = (data['t'] as num?)?.toInt() ?? habit.typeIndex
      ..targetValue = (data['tv'] as num?)?.toDouble() ?? habit.targetValue
      ..unit = data['u'] as String? ?? data['unit'] as String?
      ..comparatorIndex = (data['co'] as num?)?.toInt() ?? habit.comparatorIndex
      ..frequencyTypeIndex =
          (data['fq'] as num?)?.toInt() ?? habit.frequencyTypeIndex
      ..weekDays = weekDays
      ..intervalDays = (data['iv'] as num?)?.toInt() ?? habit.intervalDays
      ..frequencyPeriodIndex = (data['fp'] as num?)?.toInt()
      ..frequencyGoal = (data['fg'] as num?)?.toInt()
      ..startDateMs = startDateMs
      ..endDateMs = endDateMs
      ..totalCompletions = totalCompletions
      ..currentStreak = currentStreak
      ..longestStreak = longestStreak
      ..sortOrder = (data['so'] as num?)?.toInt() ?? habit.sortOrder
      ..last7Json = last7Json
      ..archived = data['ar'] == true || data['archived'] == true
      ..createdAtMs = createdAtMs
      ..connectedCourseIds = connectedCourseIds
      ..deleted = data['deleted'] == true
      ..resetAtMs = resetAtMs > 0 ? resetAtMs : habit.resetAtMs
      ..updatedAtMs = updatedAt
      ..dirty = false;
    await habit.save();
  }

  static const _habitHistoryStateKey = 'habit_history';

  Future<int> _pullHabitHistory(
    int generation,
    String uid, {
    bool full = false,
  }) async {
    if (_uid == null) return 0;
    final state = _db.syncStateForKey(_habitHistoryStateKey);
    final cursor = full ? 0 : state.lastPullMs;
    var maxSeen = cursor;
    var readCount = 0;

    final habits = _db.habits(includeDeleted: false).toList();
    if (habits.isEmpty) return 0;

    for (final habit in habits) {
      Query<Map<String, dynamic>> query = _firestore
          .collection('users')
          .doc(_uid)
          .collection('habits')
          .doc(habit.id)
          .collection('history');

      if (cursor > 0) {
        query = query.where(
          'updatedAt',
          isGreaterThan: Timestamp.fromMillisecondsSinceEpoch(cursor),
        );
      }

      final snapshot = await query.get(GetOptions(source: Source.server));
      _ensureCurrent(generation);
      readCount += snapshot.docs.length;
      for (final doc in snapshot.docs) {
        await _applyRemoteHabitHistory(uid, habit.id, doc);
        _ensureCurrent(generation);
        maxSeen = max(maxSeen, timestampToMs(doc.data()['updatedAt']));
      }
    }

    state.lastPullMs = max(state.lastPullMs, maxSeen);
    await _db.putSyncState(state);
    return readCount;
  }

  Future<void> _applyRemoteHabitHistory(
    String uid,
    String habitId,
    QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
  ) async {
    final data = snapshot.data();
    final updatedAt = timestampToMs(data['updatedAt']);
    final habit = _db.getHabitById(habitId);
    final resetAtMs = habit?.resetAtMs ?? 0;
    if (resetAtMs > 0 && updatedAt < resetAtMs) {
      return;
    }
    final dateKey =
        snapshot.id; // firestore history ids are datekeys (yyyy-mm-dd)
    final id = '${habitId}_$dateKey';

    var history = _db.getHabitHistoryById(id);
    if (history == null) {
      history = LocalHabitHistory(
        id: id,
        uid: uid,
        habitId: habitId,
        dateKey: dateKey,
        completedAtMs: timestampToMs(data['ts'] ?? data['timestamp']),
        updatedAtMs: updatedAt,
        value: (data['v'] ?? data['value'] as num?)?.toDouble() ?? 1.0,
        manualValue: (data['m'] as num?)?.toDouble(),
        note: data['note'] as String?,
        dirty: false,
        deleted: data['deleted'] == true,
      );
      await _db.putHabitHistory(history);
      return;
    }

    // skip when local is dirty or newer/equal
    if (history.dirty || history.updatedAtMs >= updatedAt) return;

    history
      ..completedAtMs = timestampToMs(data['ts'] ?? data['timestamp'])
      ..value = (data['v'] ?? data['value'] as num?)?.toDouble() ?? 1.0
      ..manualValue = (data['m'] as num?)?.toDouble()
      ..note = (data['note'] as String?)
      ..deleted = data['deleted'] == true
      ..updatedAtMs = updatedAt
      ..dirty = false;
    await history.save();
  }

  Future<void> _clearLocalHabitProgressForReset(
    LocalHabit habit,
    int resetAtMs,
  ) async {
    final entries = _db
        .habitHistoryForHabit(habit.id, includeDeleted: true)
        .toList();
    for (final entry in entries) {
      await _db.habitHistoryBox.delete(entry.id);
    }
    habit
      ..totalCompletions = 0
      ..currentStreak = 0
      ..longestStreak = 0
      ..last7Json = '{}'
      ..resetAtMs = resetAtMs
      ..resetPending = false
      ..updatedAtMs = max(habit.updatedAtMs, resetAtMs)
      ..dirty = false;
    await habit.save();
  }

  Map<String, dynamic> _sessionToRemote(LocalSession session) {
    return {
      'uid': session.uid,
      'courseId': session.courseId,
      'startUtc': Timestamp.fromMillisecondsSinceEpoch(session.startUtcMs),
      'endUtc': Timestamp.fromMillisecondsSinceEpoch(session.endUtcMs),
      'seconds': session.seconds,
      'kind': session.kind,
      'notes': session.notes,
      'createdAt': Timestamp.fromMillisecondsSinceEpoch(session.createdAtMs),
      'deleted': session.deleted,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> _goalToRemote(LocalGoal goal) {
    return {
      'uid': goal.uid,
      'hours': goal.hours,
      'deleted': goal.deleted,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  int _now() => DateTime.now().toUtc().millisecondsSinceEpoch;

  bool _computeOnlineStatus(dynamic payload) {
    if (payload is ConnectivityResult) {
      return payload != ConnectivityResult.none;
    }
    if (payload is List<ConnectivityResult>) {
      return payload.any((result) => result != ConnectivityResult.none);
    }
    return false;
  }

  void addAfterPullListener(Future<void> Function() listener) {
    _afterPullListeners.add(listener);
  }

  void removeAfterPullListener(Future<void> Function() listener) {
    _afterPullListeners.remove(listener);
  }

  Future<void> _notifyAfterPullListeners() async {
    for (final listener in List<Future<void> Function()>.from(
      _afterPullListeners,
    )) {
      try {
        await listener();
      } catch (_) {}
    }
  }
}

// thrown inside a run that outlived stop, so it ends without touching the next account
class _StaleRun implements Exception {
  const _StaleRun();
}

class _FollowUp {
  final done = Completer<void>();
  bool pull = false;
  bool full = false;
  bool startup = false;
  bool force = false;
}
