import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/features/groups/groups.dart';

class _FakeUser implements User {
  _FakeUser(this.uid);

  @override
  final String uid;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuth implements FirebaseAuth {
  @override
  User? currentUser;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFirestore implements FirebaseFirestore {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeProfiles implements PublicProfileSource {
  @override
  Future<PublicProfile?> fetch(String uid) async =>
      PublicProfile(uid: uid, profileName: 'Aru');

  @override
  Stream<PublicProfile?> watch(String uid) => const Stream.empty();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory directory;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('group_service_cache');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => directory.path,
        );
  });

  tearDownAll(() async {
    await Storage.closeForSignOut();
    await directory.delete(recursive: true);
  });

  test(
    'member profiles cached for one account are not shown to the next',
    () async {
      final auth = _FakeAuth()..currentUser = _FakeUser('first');
      final service = GroupService(
        firestore: _FakeFirestore(),
        auth: auth,
        profileSource: _FakeProfiles(),
      );
      await Storage.configureForUser('first');
      await service.getCachedMemberProfile(groupId: 'g', userId: 'peer');
      await service.fetchAndCacheMemberProfile(groupId: 'g', userId: 'peer');

      auth.currentUser = _FakeUser('second');
      await Storage.configureForUser('second');

      expect(
        await service.getCachedMemberProfile(groupId: 'g', userId: 'peer'),
        isNull,
      );
      expect(
        service.isMemberProfileStale(groupId: 'g', userId: 'peer'),
        isTrue,
      );
    },
  );
}
