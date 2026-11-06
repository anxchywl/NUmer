import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

// one write as the server would receive it
class RecordedWrite {
  RecordedWrite(
    this.path,
    this.data, {
    this.merge = false,
    this.delete = false,
  });

  final String path;
  final Map<String, dynamic>? data;
  final bool merge;
  final bool delete;
}

// a firestore that records committed writes and rejects the paths it is told to
class RecordingFirestore implements FirebaseFirestore {
  final committed = <RecordedWrite>[];
  final rejected = <String>{};
  var rejectCode = 'permission-denied';
  final unanswered = <String>{};
  // writes whose acknowledgement wait runs out
  final timedOut = <String>{};
  final docs = <String, Map<String, dynamic>>{};
  final pages = <String, List<QueryDocumentSnapshot<Map<String, dynamic>>>>{};
  // server reads of a document that fail with these codes, one per read, before they answer
  final failingGets = <String, List<String>>{};
  // documents answered from the device because the server cannot be reached
  final cached = <String>{};
  var reconnects = 0;
  // how long each collection read takes to answer
  var pageDelay = Duration.zero;
  var commits = 0;

  List<RecordedWrite> writesTo(String path) =>
      committed.where((w) => w.path == path).toList();

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _Collection(this, path);

  @override
  WriteBatch batch() => _Batch(this);

  @override
  Future<void> disableNetwork() async {}

  @override
  Future<void> enableNetwork() async => reconnects++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class RecordedDoc implements QueryDocumentSnapshot<Map<String, dynamic>> {
  RecordedDoc(this.id, this._data);

  @override
  final String id;

  final Map<String, dynamic> _data;

  // set when a query returns the document, so a delete can name it
  DocumentReference<Map<String, dynamic>>? _reference;

  @override
  DocumentReference<Map<String, dynamic>> get reference => _reference!;

  @override
  bool get exists => true;

  @override
  Map<String, dynamic> data() => _data;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _Snapshot implements DocumentSnapshot<Map<String, dynamic>> {
  _Snapshot(this._data, {this.isCached = false});

  final Map<String, dynamic>? _data;
  final bool isCached;

  @override
  SnapshotMetadata get metadata => _Metadata(isCached);

  @override
  bool get exists => _data != null;

  @override
  Map<String, dynamic>? data() => _data;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Metadata implements SnapshotMetadata {
  _Metadata(this.isFromCache);

  @override
  final bool isFromCache;

  @override
  bool get hasPendingWrites => false;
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

  final RecordingFirestore owner;

  @override
  final String path;

  @override
  String get id => path.split('/').last;

  @override
  CollectionReference<Map<String, dynamic>> collection(String name) =>
      _Collection(owner, '$path/$name');

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async {
    // a write the server never answers
    if (owner.unanswered.contains(path)) return Completer<void>().future;
    if (owner.rejected.contains(path)) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: owner.rejectCode,
      );
    }
    owner.committed.add(
      RecordedWrite(path, data, merge: options?.merge ?? false),
    );
  }

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async {
    final failures = owner.failingGets[path];
    final fromServer = options?.source == Source.server;
    if (fromServer && failures != null && failures.isNotEmpty) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: failures.removeAt(0),
      );
    }
    return _Snapshot(owner.docs[path], isCached: owner.cached.contains(path));
  }

  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _Collection implements CollectionReference<Map<String, dynamic>> {
  _Collection(this.owner, this.path);

  final RecordingFirestore owner;

  @override
  final String path;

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
  }) => this;

  @override
  Query<Map<String, dynamic>> orderBy(
    Object field, {
    bool descending = false,
  }) => this;

  @override
  Query<Map<String, dynamic>> limit(int limit) => this;

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) => const Stream.empty();

  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([GetOptions? options]) async {
    if (owner.pageDelay > Duration.zero) await Future.delayed(owner.pageDelay);
    final docs = owner.pages.remove(path) ?? const [];
    for (final doc in docs) {
      if (doc is RecordedDoc) {
        doc._reference = _Document(owner, '$path/${doc.id}');
      }
    }
    return _Page(docs);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Batch implements WriteBatch {
  _Batch(this.owner);

  final RecordingFirestore owner;
  final _writes = <RecordedWrite>[];

  @override
  void delete(DocumentReference document) =>
      _writes.add(RecordedWrite(document.path, null, delete: true));

  @override
  void set<T>(DocumentReference<T> document, T data, [SetOptions? options]) =>
      _writes.add(
        RecordedWrite(
          document.path,
          data as Map<String, dynamic>,
          merge: options?.merge ?? false,
        ),
      );

  @override
  Future<void> commit() async {
    owner.commits++;
    if (_writes.any((w) => owner.timedOut.contains(w.path))) {
      throw TimeoutException('no answer');
    }
    if (_writes.any((w) => owner.rejected.contains(w.path))) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: owner.rejectCode,
      );
    }
    owner.committed.addAll(_writes);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
