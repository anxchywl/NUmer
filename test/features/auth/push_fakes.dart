import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class FakeUser implements User {
  FakeUser(this.uid);

  @override
  final String uid;

  @override
  bool get emailVerified => true;

  @override
  String? get displayName => 'Aru';

  @override
  String? get email => 'a@x.test';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeAuth implements FirebaseAuth {
  FakeAuth(this.log);

  final List<String> log;
  final users = StreamController<User?>();
  Object? signOutFailure;

  @override
  Stream<User?> authStateChanges() => users.stream;

  @override
  Future<void> signOut() async {
    final failure = signOutFailure;
    if (failure != null) throw failure;
    log.add('sign out');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSettings implements NotificationSettings {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeMessaging implements FirebaseMessaging {
  FakeMessaging(this.log);

  final List<String> log;
  final refreshes = StreamController<String>.broadcast();
  Completer<String>? pendingToken;
  Object? deleteFailure;
  bool deleteHangs = false;

  @override
  Future<void> setAutoInitEnabled(bool enabled) async {}

  @override
  Future<NotificationSettings> requestPermission({
    bool alert = true,
    bool announcement = false,
    bool badge = true,
    bool carPlay = false,
    bool criticalAlert = false,
    bool provisional = false,
    bool sound = true,
    bool providesAppNotificationSettings = false,
  }) async {
    log.add('request permission');
    return _FakeSettings();
  }

  @override
  Future<void> setForegroundNotificationPresentationOptions({
    bool alert = false,
    bool badge = false,
    bool sound = false,
  }) async {}

  @override
  Future<String?> getToken({String? vapidKey}) {
    log.add('get push token');
    return pendingToken?.future ?? Future.value('phone');
  }

  @override
  Stream<String> get onTokenRefresh => refreshes.stream;

  @override
  Future<void> deleteToken() async {
    log.add('delete push token');
    final failure = deleteFailure;
    if (failure != null) throw failure;
    if (deleteHangs) await Completer<void>().future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class FakeSnapshot implements DocumentSnapshot<Map<String, dynamic>> {
  FakeSnapshot([
    this.fields = const {'profileName': 'Aru', 'displayName': 'Aru'},
  ]);

  final Map<String, dynamic> fields;

  @override
  bool get exists => true;

  @override
  Map<String, dynamic> data() => fields;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeDocument implements DocumentReference<Map<String, dynamic>> {
  _FakeDocument(this.owner, this.path);

  final FakeFirestore owner;

  @override
  final String path;

  @override
  CollectionReference<Map<String, dynamic>> collection(String name) =>
      _FakeCollection(owner, '$path/$name');

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([GetOptions? options]) =>
      Future.value(FakeSnapshot());

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async =>
      owner.log.add('set $path');

  @override
  Future<void> delete() async {
    owner.log.add('delete $path');
    final failure = owner.deleteFailure;
    if (failure != null) throw failure;
    if (owner.deletesHang) await Completer<void>().future;
  }

  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) {
    owner.log.add('listen $path');
    return owner.documentStreams[path]?.stream ?? const Stream.empty();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeCollection implements CollectionReference<Map<String, dynamic>> {
  _FakeCollection(this.owner, this.path);

  final FakeFirestore owner;

  @override
  final String path;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? id]) =>
      _FakeDocument(owner, '$path/$id');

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
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeFirestore implements FirebaseFirestore {
  FakeFirestore(this.log);

  final List<String> log;
  Object? deleteFailure;
  bool deletesHang = false;
  final documentStreams =
      <String, StreamController<DocumentSnapshot<Map<String, dynamic>>>>{};

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _FakeCollection(this, path);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
