import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class Online implements Connectivity {
  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => [
    ConnectivityResult.wifi,
  ];

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      const Stream.empty();
}

// keeps documents the way the server does: nested maps merge, an update touches only the
// fields it names and needs the document; every account sees the same tree, so two accounts
// stand for two devices of one user
class MergingFirestore implements FirebaseFirestore {
  final docs = <String, Map<String, dynamic>>{};
  // paths that refuse every write, with the code they answer
  final failing = <String, String>{};
  // fields of each habit write in order, nested ones by their path
  final sent = <String, List<Set<String>>>{};
  Future<void> Function()? afterCommit;
  var _clock = DateTime.now().millisecondsSinceEpoch;

  Timestamp now() => Timestamp.fromMillisecondsSinceEpoch(_clock += 1000);

  static String shared(String path) =>
      path.replaceFirst(RegExp('^users/[^/]+/'), '');

  Map<String, dynamic> read(String path) => docs[shared(path)]!;

  // what another device wrote while this one was offline
  void write(String path, Map<String, dynamic> fields) {
    _merge(docs.putIfAbsent(shared(path), () => {}), fields);
    docs[shared(path)]!['updatedAt'] = now();
  }

  void _merge(Map<String, dynamic> to, Map<String, dynamic> from) {
    from.forEach((key, value) => _put(to, key, value));
  }

  void _put(Map<String, dynamic> to, String key, Object? value) {
    if (value == FieldValue.delete()) {
      to.remove(key);
    } else if (value == FieldValue.serverTimestamp()) {
      to[key] = now();
    } else if (value is Map && value.isNotEmpty) {
      final next = to[key] is Map
          ? Map<String, dynamic>.from(to[key] as Map)
          : <String, dynamic>{};
      _merge(next, Map<String, dynamic>.from(value));
      to[key] = next;
    } else {
      to[key] = value;
    }
  }

  void _update(Map<String, dynamic> to, Map<String, dynamic> fields) {
    fields.forEach((path, value) {
      var at = to;
      final parts = path.split('.');
      for (final part in parts.take(parts.length - 1)) {
        at = at[part] = Map<String, dynamic>.from(at[part] as Map? ?? {});
      }
      // a map named by an update replaces the one that is there
      if (value is Map) at.remove(parts.last);
      _put(at, parts.last, value);
    });
  }

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _Query(this, path);

  @override
  WriteBatch batch() => _Batch(this);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _Snapshot implements QueryDocumentSnapshot<Map<String, dynamic>> {
  _Snapshot(this._owner, this._path, this._data);

  final MergingFirestore _owner;
  final String _path;
  final Map<String, dynamic>? _data;

  @override
  String get id => _path.split('/').last;

  @override
  bool get exists => _data != null;

  @override
  Map<String, dynamic> data() => _data ?? {};

  @override
  DocumentReference<Map<String, dynamic>> get reference =>
      _Document(_owner, _path);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _Page implements QuerySnapshot<Map<String, dynamic>> {
  _Page(this.docs);

  @override
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _Document implements DocumentReference<Map<String, dynamic>> {
  _Document(this.owner, this.path);

  final MergingFirestore owner;

  @override
  final String path;

  @override
  CollectionReference<Map<String, dynamic>> collection(String name) =>
      _Query(owner, '$path/$name');

  // only the user document is written outside a batch, no test here reads it
  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async {}

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async => _Snapshot(owner, path, null);

  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _Query implements CollectionReference<Map<String, dynamic>> {
  _Query(this.owner, this.path, [this.after]);

  final MergingFirestore owner;

  @override
  final String path;
  final Timestamp? after;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? id]) =>
      _Document(owner, '$path/$id');

  @override
  Query<Map<String, dynamic>> where(
    Object field, {
    Object? isEqualTo,
    Object? isNotEqualTo,
    Object? isLessThan,
    Object? isLessThanOrEqualTo,
    Object? isGreaterThan,
    Object? isGreaterThanOrEqualTo,
    Object? arrayContains,
    Iterable<Object?>? arrayContainsAny,
    Iterable<Object?>? whereIn,
    Iterable<Object?>? whereNotIn,
    bool? isNull,
  }) => _Query(owner, path, isGreaterThan as Timestamp?);

  @override
  Query<Map<String, dynamic>> orderBy(
    Object field, {
    bool descending = false,
  }) => this;

  @override
  Query<Map<String, dynamic>> limit(int limit) => this;

  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([GetOptions? options]) async {
    final parent = MergingFirestore.shared(path);
    final after = this.after;
    return _Page([
      for (final MapEntry(:key, :value) in owner.docs.entries)
        if (key.startsWith('$parent/') &&
            !key.substring(parent.length + 1).contains('/') &&
            (after == null ||
                (value['updatedAt'] as Timestamp).compareTo(after) > 0))
          _Snapshot(
            owner,
            '$path/${key.split('/').last}',
            Map<String, dynamic>.from(value),
          ),
    ]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

typedef _Write = ({String path, Map<String, dynamic>? data, bool isUpdate});

class _Batch implements WriteBatch {
  _Batch(this.owner);

  final MergingFirestore owner;
  final _writes = <_Write>[];

  void _add(DocumentReference to, Object? data, {bool isUpdate = false}) =>
      _writes.add((
        path: MergingFirestore.shared(to.path),
        data: data as Map<String, dynamic>?,
        isUpdate: isUpdate,
      ));

  @override
  void delete(DocumentReference document) => _add(document, null);

  @override
  void set<T>(DocumentReference<T> document, T data, [SetOptions? options]) {
    assert(options?.merge ?? false, 'only merges are kept here');
    _add(document, data);
  }

  @override
  void update(DocumentReference document, Map<String, dynamic> data) =>
      _add(document, data, isUpdate: true);

  Never _fail(String code) =>
      throw FirebaseException(plugin: 'cloud_firestore', code: code);

  @override
  Future<void> commit() async {
    for (final (:path, data: _, :isUpdate) in _writes) {
      if (owner.failing[path] case final code?) _fail(code);
      if (isUpdate && !owner.docs.containsKey(path)) _fail('not-found');
    }
    for (final (:path, :data, :isUpdate) in _writes) {
      if (data == null) {
        owner.docs.remove(path);
        continue;
      }
      owner.sent.putIfAbsent(path, () => []).add(data.keys.toSet());
      final doc = owner.docs.putIfAbsent(path, () => {});
      isUpdate ? owner._update(doc, data) : owner._merge(doc, data);
    }
    if (owner.afterCommit case final callback?) await callback();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
