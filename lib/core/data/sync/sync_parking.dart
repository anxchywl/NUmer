import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:numer_app/core/data/entities/entities.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/sync/sync_batches.dart';
import 'package:numer_app/core/observability/crash_reporter.dart';

// names the record by type and id only, never by its contents
class SyncRecordRejected implements Exception {
  const SyncRecordRejected(this.key, this.code);

  final String key;
  final String code;

  @override
  String toString() => 'SyncRecordRejected: $key ($code)';
}

// serverAtMs is the latest server time the device had seen when the record was refused
typedef _Parked = ({int version, int build, int atMs, int serverAtMs});

// a rejected record stays dirty and is skipped until it changes, the app updates or a day passes
class ParkedWrites {
  ParkedWrites(this._db, this._crash, {int? appBuild, int Function()? now})
    : _build = appBuild ?? 0,
      _now = now ?? (() => DateTime.now().toUtc().millisecondsSinceEpoch);

  static const metaKey = 'sync_parked_v2';
  static const retryAfter = Duration(hours: 24);

  final LocalDatabase _db;
  final CrashReporter _crash;
  final int _build;
  final int Function() _now;
  Map<String, _Parked>? _cache;
  int _cachedAt = -1;
  // bumped by a forget from a pull, so no cached map writes a removed entry back
  static int _forgets = 0;

  // read once per push, so a lookup per record costs no meta read
  Map<String, _Parked> get _parked {
    if (_cache == null || _cachedAt != _forgets) {
      _cache = _load();
      _cachedAt = _forgets;
    }
    return _cache!;
  }

  Map<String, _Parked> _load() {
    final raw = _db.getMeta(metaKey);
    if (raw is! Map) return {};
    return {
      for (final MapEntry(:key, :value) in raw.entries)
        if (value is Map &&
            value['v'] is int &&
            value['b'] is int &&
            value['t'] is int)
          '$key': (
            version: value['v'] as int,
            build: value['b'] as int,
            atMs: value['t'] as int,
            serverAtMs: value['s'] is int ? value['s'] as int : 0,
          ),
    };
  }

  void reload() => _cache = null;

  bool _current(_Parked entry) =>
      entry.build == _build && _now() - entry.atMs < retryAfter.inMilliseconds;

  bool get isEmpty => !_parked.values.any(_current);

  bool isParked(SyncEntity item) =>
      isKeyParked(UnackedWrites.keyOf(item), item.updatedAtMs);

  // refused before, whether or not it is still held back
  bool wasParked(SyncEntity item) =>
      _parked.containsKey(UnackedWrites.keyOf(item));

  bool isKeyParked(String key, int version) {
    final entry = _parked[key];
    return entry != null && entry.version == version && _current(entry);
  }

  // a copy another device wrote after the refusal replaces the refused one, unless the record
  // was edited here since
  static Future<bool> healedByRemote(
    LocalDatabase db,
    SyncEntity item,
    int remoteUpdatedAtMs,
  ) async {
    final raw = db.getMeta(metaKey);
    if (raw is! Map) return false;
    final key = UnackedWrites.keyOf(item);
    final entry = raw[key];
    if (entry is! Map || entry['v'] != item.updatedAtMs) return false;
    final serverAt = entry['s'] is int ? entry['s'] as int : 0;
    if (remoteUpdatedAtMs <= serverAt) return false;
    _forgets++;
    await db.putMeta(metaKey, {...raw}..remove(key));
    return true;
  }

  Future<void> park(
    SyncEntity item,
    FirebaseException error,
    int version, {
    int serverAtMs = 0,
  }) => parkKey(
    UnackedWrites.keyOf(item),
    version,
    error,
    serverAtMs: serverAtMs,
  );

  Future<void> parkKey(
    String key,
    int version,
    FirebaseException error, {
    int serverAtMs = 0,
  }) async {
    _parked[key] = (
      version: version,
      build: _build,
      atMs: _now(),
      serverAtMs: serverAtMs,
    );
    await _save();
    _crash.recordError(SyncRecordRejected(key, error.code), StackTrace.current);
  }

  Future<void> releaseClean(Iterable<SyncEntity> items) => release([
    for (final item in items)
      if (!item.dirty) UnackedWrites.keyOf(item),
  ]);

  // a parked record that later went through needs no attention any more
  Future<void> release(Iterable<String> keys) async {
    final parked = _parked;
    if (parked.isEmpty) return;
    final before = parked.length;
    parked.removeWhere((key, _) => keys.contains(key));
    if (parked.length == before) return;
    await _save();
  }

  Future<void> _save() => _db.putMeta(metaKey, {
    for (final MapEntry(:key, :value) in _parked.entries)
      key: {
        'v': value.version,
        'b': value.build,
        't': value.atMs,
        's': value.serverAtMs,
      },
  });
}
