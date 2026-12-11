import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:numer_app/core/data/active_session_write.dart';
import 'package:numer_app/core/data/device_claim.dart';
import 'package:numer_app/core/data/entities.dart';
import 'package:numer_app/core/data/habit_sync.dart';
import 'package:numer_app/core/data/local_database.dart';
import 'package:numer_app/core/data/session_sync.dart';
import 'package:numer_app/core/data/study_sync.dart';
import 'package:numer_app/core/data/sync_batches.dart';
import 'package:numer_app/core/data/sync_parking.dart';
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
    bool Function()? isSignedIn,
    int Function()? now,
  }) : _appBuild = appBuild,
       _clock = now ?? (() => DateTime.now().toUtc().millisecondsSinceEpoch),
       _isSignedIn =
           isSignedIn ?? (() => FirebaseAuth.instance.currentUser != null),
       _crash = crashReporter ?? NoopCrashReporter(),
       _firestore = firestore ?? FirebaseFirestore.instance,
       _connectivity = connectivity ?? Connectivity(),
       _db = database ?? LocalDatabase.instance;

  final FirebaseFirestore _firestore;
  final Connectivity _connectivity;
  final LocalDatabase _db;
  final int? _appBuild;
  final CrashReporter _crash;
  final bool Function() _isSignedIn;
  final _unacked = UnackedWrites();
  late final _parked = ParkedWrites(_db, _crash, appBuild: _appBuild);
  bool _stopping = false;
  bool _refusalReported = false;
  final int Function() _clock;
  late final _claim = DeviceClaim(_now);
  final SyncSchedule _schedule = const SyncSchedule();

  SyncStatus _status = SyncStatus.offline;
  SyncStatus get status => _status;
  bool get hasPulledUser => _hasPulledUser;
  String? get uid => _uid;
  // records the server refused, kept on the device and shown in the sync line
  bool get hasParkedRecords => _uid != null && !_parked.isEmpty;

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
  static const _transient = {'unavailable', 'deadline-exceeded'};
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

    await _checkConnectivity();
    _isRunning = true;
    // reflect initial connectivity for the ui, refined again during sync
    if (_online) {
      _setStatus(_isSyncing ? SyncStatus.syncing : SyncStatus.upToDate);
    } else {
      _setStatus(SyncStatus.offline);
    }

    _connectivitySub = _connectivity.onConnectivityChanged.listen((
      List<ConnectivityResult> results,
    ) {
      final nowOnline = isOnline(results);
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
      _stopping = true;
      try {
        await beforeStop().timeout(_beforeStopTimeout);
      } on TimeoutException catch (error, stack) {
        _crash.recordError(error, stack);
      } finally {
        _stopping = false;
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
    _parked.reload();
    _refusalReported = false;
    _claim.reset();
    _online = false;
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
        // a refused account or a failed push still pulls, so copies from other devices arrive
        Object? pushFailure;
        try {
          await pushDirty();
        } on SyncAccountRefused catch (error) {
          pushFailure = error;
        } on FirebaseException catch (error) {
          if (!_transient.contains(error.code)) rethrow;
          pushFailure = error;
        }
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
        if (pushFailure != null) throw pushFailure;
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

    _parked.reload();
    final run = PushRun(skipsRefusals: _stopping);
    try {
      if (!_stopping && _claimed) {
        await _claim.answered(_claimWrite(uid), () => !stale());
        if (stale()) return;
        final refusal = _claim.refusal;
        if (refusal != null) throw refusal;
        if (_claim.accepted) run.accepted = true;
      }
      final userDoc = _db.userDocOrNull;

      if (userDoc != null && userDoc.dirty) {
        // on a fresh device with no cached profile, dont overwrite remote fields with local defaults until the remote user is pulled
        if (!(_bootstrapping && !_hasPulledUser)) {
          await _pushUser(uid, userDoc, generation, run);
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
          skip: _parked.isParked,
          wasParked: _parked.wasParked,
          onRejected: _park,
          run: run,
        );
        if (stale()) return;
        await _parked.releaseClean(items);
      }

      if (stale()) return;
      final dirtyCourses = _db.dirtyCourses();
      await pushChunk(dirtyCourses, _setter(uid, 'courses', courseToRemote));

      if (stale()) return;
      final dirtySessions = _db.dirtySessions();
      await pushChunk(dirtySessions, _setter(uid, 'sessions', sessionToRemote));

      if (stale()) return;
      // a server delete would leave other devices with the goal, so it stays as deleted
      final dirtyGoals = _db.dirtyGoals();
      await pushChunk(dirtyGoals, _setter(uid, 'goals', goalToRemote));

      if (stale()) return;
      final dirtyGrades = _db.dirtyCourseGrades();
      await pushChunk(
        dirtyGrades,
        _setter(uid, 'courseGrades', courseGradeToRemote),
      );

      if (stale()) return;
      final dirtySemesters = _db.dirtySemesters();
      await pushChunk(
        dirtySemesters,
        _setter(uid, 'semesters', semesterToRemote),
      );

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
        // a deleted habit stays as deleted for other devices, its history goes with it
        if (habit.deleted || habit.resetPending) {
          await deleteRemoteHabitHistory(_firestore, uid, habit.id);
          habit.resetPending = false;
        }
        batch.set(ref, habitToRemote(habit), SetOptions(merge: true));
      });

      if (stale()) return;
      await Future.wait([for (final h in dirtyHabits) _db.putHabit(h)]);
      if (stale()) return;

      final dirtyHistory = await habitHistoryToPush(_db);
      if (stale()) return;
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
      await run.settle();

      if (rootCall) _setStatus(SyncStatus.upToDate);
    } on _StaleRun {
      return;
    } catch (err, stack) {
      if (err is SyncAccountRefused && !_refusalReported && !stale()) {
        _refusalReported = true;
        _crash.recordError(err, stack);
      }
      if (rootCall && !stale()) {
        lastError = err.toString();
        _setStatus(SyncStatus.offline);
      }
      rethrow;
    } finally {
      if (rootCall && generation == _generation) _release();
    }
  }

  Future<void> Function(WriteBatch batch, T item) _setter<T extends SyncEntity>(
    String uid,
    String collection,
    Map<String, dynamic> Function(T item) toRemote,
  ) =>
      (batch, item) async => batch.set(
        _firestore
            .collection('users')
            .doc(uid)
            .collection(collection)
            .doc(item.id),
        toRemote(item),
        SetOptions(merge: true),
      );

  // signed out, every write is refused, which says nothing about the record
  bool get _mayPark => _isSignedIn();

  Future<void> _park(SyncEntity item, FirebaseException error, int sent) async {
    // the push at sign-out leaves the record dirty on the device and goes on with the rest
    if (_stopping) return;
    if (!_mayPark) throw SyncAccountRefused(error.code);
    await _parked.park(item, error, sent, serverAtMs: _db.latestPullMs());
    notifyListeners();
  }

  Future<int> pullSince({bool full = false}) async {
    final uid = _uid;
    if (uid == null) return 0;
    final generation = _generation;
    var readCount = 0;
    readCount += await _pullUser(generation, full: full);
    // the order keeps courses ahead of the grades, sessions and goals that name them
    final pulls = [
      ('courses', _coursesStateKey, 250, applyRemoteCourse),
      ('courseGrades', _courseGradesStateKey, 250, applyRemoteCourseGrade),
      ('semesters', _semestersStateKey, 200, applyRemoteSemester),
      ('sessions', _sessionsStateKey, 200, applyRemoteSession),
      ('goals', _goalsStateKey, 200, applyRemoteGoal),
      ('habits', _habitsStateKey, 200, applyRemoteHabit),
    ];
    for (final (collection, stateKey, limit, apply) in pulls) {
      readCount += await _pullCollection(
        generation,
        collection: collection,
        stateKey: stateKey,
        mapper: (doc) => apply(_db, uid: uid, id: doc.id, data: doc.data()),
        full: full,
        limit: limit,
      );
    }
    readCount += await pullHabitHistory(
      _firestore,
      _db,
      uid,
      stateKey: _habitHistoryStateKey,
      full: full,
      ensureCurrent: () => _ensureCurrent(generation),
    );
    _ensureCurrent(generation);
    // a pull may have healed parked records
    _parked.reload();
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
    _online = isOnline(value);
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

  Future<void> Function() _claimWrite(String uid) {
    final deviceId = _deviceId;
    return () async {
      if (deviceId == null) return;
      await writeDeviceClaim(
        _firestore.collection('users').doc(uid),
        deviceId: deviceId,
        appBuild: _appBuild,
      );
    };
  }

  // listening before the claim would read the old claim and sign this device out
  void _claimOnce() {
    if (_claimed) return;
    _claimed = true;
    // fire-and-forget, the heartbeat must not block startup
    final uid = _uid;
    if (uid != null) _claim.send(_claimWrite(uid), () => _uid == uid);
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

  Future<void> _pushUser(
    String uid,
    LocalUserDoc doc,
    int generation,
    PushRun run,
  ) async {
    // an unanswered write of this same version would only wait 30 s again
    final key = 'user:$uid';
    final sent = doc.updatedAtMs;
    if (_unacked.isKeyPending(key, sent) || _parked.isKeyParked(key, sent)) {
      return;
    }
    final flags = userPushFlags(_db);
    final payload = userToRemote(doc, flags: flags);
    final base = readUserBase(_db);
    // a field this device did not edit would overwrite an edit made on another one
    final changes = base == null ? payload : changedUserFields(payload, base);
    if (changes.isNotEmpty) {
      final write = _firestore.collection('users').doc(uid).set({
        ...changes,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      _unacked.track({key: sent}, write);
      try {
        await write.timeout(syncAckTimeout);
      } on FirebaseException catch (error) {
        if (!isRejection(error)) rethrow;
        _ensureCurrent(generation);
        // the push at sign-out leaves the doc dirty on the device
        if (_stopping) return;
        // the doc of a signed-in owner is refused only when the whole account is
        if (!_mayPark || error.code == 'permission-denied') {
          throw SyncAccountRefused(error.code);
        }
        await _parked.parkKey(key, sent, error, serverAtMs: _db.latestPullMs());
        return notifyListeners();
      }
      _ensureCurrent(generation);
      await run.accept();
      await _parked.release([key]);
    }
    // an edit made while the write was in flight is newer and stays dirty for the next push
    if (doc.updatedAtMs != sent) return;
    await clearUserPushFlags(_db, flags);
    await saveUserBase(_db, baseAfterPush(base, changes));
    doc.dirty = false;
    await doc.save();
    final state = _db.syncStateForKey(_userStateKey);
    state.lastPushMs = _now();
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
    final remote = snapshot.data();
    if (remote == null) return reads;
    final updatedAt = timestampToMs(remote['updatedAt']);
    final local = _db.ensureUserDoc();
    final state = _db.syncStateForKey(_userStateKey);
    final preferRemote = _bootstrapping || !_db.hasBootstrapCache();
    final resolvedUpdatedAt = updatedAt > 0 ? updatedAt : _now();
    final base = readUserBase(_db);
    final edits = local.dirty && !preferRemote && base != null
        ? changedUserFields(userToRemote(local), base)
        : const <String, dynamic>{};
    var data = remote;

    if (!preferRemote) {
      // both times come from the server, the device clock may be off
      final seen = updatedAt > 0 && updatedAt <= state.lastPullMs;
      if (seen && (local.dirty || !full)) return reads;
      if (local.dirty && base == null) {
        // without a record of what the server held, local edits win whole
        await logLocalWins(_db, local, 'users', updatedAt);
        return reads;
      }
      if (edits.isNotEmpty) {
        data = mergeLocalUserEdits(remote, userToRemote(local), base!);
      }
    }

    final localUpdatedAtMs = local.updatedAtMs;
    // terms accepted before the first pull of a new install still have to reach the server
    final termsAhead = local.dirty && termsAheadOf(local, remote);
    await seedUserMeta(_db, data, overwrite: _bootstrapping);
    applyRemoteUserFields(local, data, updatedAtMs: resolvedUpdatedAt);
    final remoteBootstrapVersion = (data['bootstrapVersion'] as num?)?.toInt();
    if (remoteBootstrapVersion != null) {
      local.bootstrapVersion = remoteBootstrapVersion;
    }
    // this device's own edits still have to go out
    if (edits.isNotEmpty || termsAhead) {
      local
        ..dirty = true
        ..updatedAtMs = max(localUpdatedAtMs, resolvedUpdatedAt);
    }
    await local.save();
    await saveUserBase(_db, userFingerprints(remote));
    // the cursor compares server times only, a missing one must not pull it to the device clock
    if (updatedAt > 0) state.lastPullMs = max(state.lastPullMs, updatedAt);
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

  static const _habitHistoryStateKey = 'habit_history';

  int _now() => _clock();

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
