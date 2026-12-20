// ignore_for_file: subtype_of_sealed_class, must_be_immutable
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

typedef Json = Map<String, dynamic>;

// holds documents by their path, notes what was asked and answers when a test says so
class FakeStore implements FirebaseFirestore {
  final docs = <String, Json>{};

  // every query that was opened, with its filters
  final opened = <FakeQuery>[];

  // thrown by every read from the server and every transaction
  Object? failure;

  // never answers at all
  bool isSilent = false;

  Future<T> answer<T>(T Function() read) {
    if (isSilent) return Completer<T>().future;
    if (failure case final failure?) return Future.error(failure);
    return Future.value(read());
  }

  @override
  CollectionReference<Json> collection(String path) => FakeQuery(this, path);

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> handler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async {
    await answer(() {});
    return handler(_Transaction(this));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeQuery implements CollectionReference<Json> {
  FakeQuery(this.store, this.path, [this.filters = const {}]);

  final FakeStore store;

  @override
  final String path;
  final Json filters;
  final answers = StreamController<QuerySnapshot<Json>>.broadcast();

  void show(Map<String, Json> docs) => answers.add(_Page(_docs(docs)));

  List<QueryDocumentSnapshot<Json>> _docs(Map<String, Json> docs) => [
    for (final MapEntry(:key, :value) in docs.entries)
      _Snapshot(store, '$path/$key', value),
  ];

  @override
  DocumentReference<Json> doc([String? id]) =>
      FakeDocument(store, '$path/${id ?? 'generated'}');

  FakeQuery _with(String key, Object? value) =>
      FakeQuery(store, path, {...filters, key: value});

  @override
  Query<Json> where(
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
  }) => _with('$field', isEqualTo ?? isGreaterThan ?? arrayContains);

  @override
  Query<Json> orderBy(Object field, {bool descending = false}) => this;

  @override
  Query<Json> startAt(Iterable<Object?> values) =>
      _with('startAt', values.first);

  @override
  Query<Json> endAt(Iterable<Object?> values) => this;

  @override
  Query<Json> limit(int limit) => this;

  @override
  Stream<QuerySnapshot<Json>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) {
    store.opened.add(this);
    return answers.stream;
  }

  @override
  Future<QuerySnapshot<Json>> get([GetOptions? options]) {
    store.opened.add(this);
    // the cache of a phone that never saw them
    if (options?.source != Source.server) return Future.value(_Page(const []));
    final since = filters['updatedAt'] as DateTime;
    return store.answer(
      () => _Page(
        _docs({
          for (final MapEntry(:key, :value) in store.docs.entries)
            if (key.startsWith('$path/') &&
                (value['updatedAt'] as Timestamp).toDate().isAfter(since))
              key.substring(path.length + 1): value,
        }),
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeDocument implements DocumentReference<Json> {
  FakeDocument(this.store, this.path);

  final FakeStore store;

  @override
  final String path;

  @override
  CollectionReference<Json> collection(String name) =>
      FakeQuery(store, '$path/$name');

  @override
  Future<DocumentSnapshot<Json>> get([GetOptions? options]) =>
      store.answer(() => _Snapshot(store, path, store.docs[path]));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Transaction implements Transaction {
  _Transaction(this.store);

  final FakeStore store;

  @override
  Future<DocumentSnapshot<T>> get<T extends Object?>(
    DocumentReference<T> document,
  ) async =>
      _Snapshot(store, document.path, store.docs[document.path])
          as DocumentSnapshot<T>;

  @override
  Transaction set<T>(
    DocumentReference<T> document,
    T data, [
    SetOptions? options,
  ]) {
    store.docs[document.path] = data as Json;
    return this;
  }

  @override
  Transaction update(DocumentReference document, Json data) {
    store.docs[document.path]!.addAll(data);
    return this;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Page implements QuerySnapshot<Json> {
  _Page(this.docs);

  @override
  final List<QueryDocumentSnapshot<Json>> docs;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

DocumentSnapshot<Json> snapshotOf(Json? data, {required bool isFromCache}) =>
    _Snapshot(FakeStore(), 'groups/g', data, isFromCache: isFromCache);

class _Snapshot implements QueryDocumentSnapshot<Json> {
  _Snapshot(this.store, this.path, this._data, {this.isFromCache = false});

  final FakeStore store;
  final String path;
  final Json? _data;
  final bool isFromCache;

  @override
  String get id => path.split('/').last;

  @override
  bool get exists => _data != null;

  @override
  Json data() => _data!;

  @override
  SnapshotMetadata get metadata => _Metadata(isFromCache);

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
