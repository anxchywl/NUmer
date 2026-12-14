// ignore_for_file: subtype_of_sealed_class, must_be_immutable
import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/features/groups/groups.dart';

// every path answers from one controller per collection or document
class _Store implements FirebaseFirestore {
  final queries = <String, List<_Query>>{};

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _Collection(this, path);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Query implements Query<Map<String, dynamic>> {
  _Query(this.store, this.path) {
    store.queries.putIfAbsent(path, () => []).add(this);
  }

  final _Store store;
  final String path;
  final answers = StreamController<QuerySnapshot<Map<String, dynamic>>>();
  bool? asksForMetadata;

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
  }) {
    asksForMetadata = includeMetadataChanges;
    return answers.stream;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Collection extends _Query
    implements CollectionReference<Map<String, dynamic>> {
  _Collection(super.store, super.path);

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _Document(store, '${this.path}/$path');
}

class _Document implements DocumentReference<Map<String, dynamic>> {
  _Document(this.store, this.path);

  final _Store store;
  @override
  final String path;

  @override
  CollectionReference<Map<String, dynamic>> collection(String name) =>
      _Collection(store, '$path/$name');

  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Snapshot implements QuerySnapshot<Map<String, dynamic>> {
  _Snapshot({required this.isFromCache});

  final bool isFromCache;

  @override
  List<QueryDocumentSnapshot<Map<String, dynamic>>> get docs => const [];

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

class _User implements User {
  _User(this.uid);

  @override
  final String uid;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Auth implements FirebaseAuth {
  _Auth(String uid) : currentUser = _User(uid);

  @override
  User? currentUser;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Profiles implements PublicProfileSource {
  @override
  Future<PublicProfile?> fetch(String uid) async => null;

  @override
  Stream<PublicProfile?> watch(String uid) => const Stream.empty();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('group_streams');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => directory.path,
        );
    await Storage.configureForUser('first');
  });

  tearDownAll(() async {
    await Storage.closeForSignOut();
    await directory.delete(recursive: true);
  });

  GroupService serviceOf(_Store store, _Auth auth) =>
      GroupService(firestore: store, auth: auth, profileSource: _Profiles());

  test('an empty cache is unknown until the server confirms it', () async {
    final store = _Store();
    final known = <List<GroupMembership>?>[];
    final subscription = serviceOf(
      store,
      _Auth('first'),
    ).watchKnownMemberships('first').listen(known.add);
    final query = store.queries['users/first/groupMemberships']!.single;
    // the server's confirmation changes nothing but the metadata
    expect(query.asksForMetadata, isTrue);

    query.answers.add(_Snapshot(isFromCache: true));
    await pumpEventQueue();
    expect(known, [null]);
    query.answers.add(_Snapshot(isFromCache: false));
    await pumpEventQueue();
    expect(known.last, isEmpty);
    expect(known.last, isNotNull);
    await subscription.cancel();
  });

  test('a late cleanup leaves the stream of the next account', () async {
    final store = _Store();
    final auth = _Auth('first');
    final service = serviceOf(store, auth);
    Stream<GroupStatistics> open() =>
        service.watchGroupStatistics('g', StatisticsPeriod.last7Days);

    final old = open().listen((_) {});
    auth.currentUser = _User('second');
    final next = open().listen((_) {});
    await old.cancel();
    await pumpEventQueue();

    final later = open().listen((_) {});
    expect(store.queries['groups/g/aggregates'], hasLength(2));
    await later.cancel();
    await next.cancel();
  });
}
