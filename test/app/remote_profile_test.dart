import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';

import '../core/data/recording_firestore.dart';
import '../features/auth/auth_preparation_fakes.dart';

const _old = {
  'profileName': 'Aru',
  'displayName': 'Aru',
  'major': 'CS',
  'profileContact': '@aru',
  'profileGoal': 'Pass',
  'profileComplete': true,
  'onboardingCompleted': true,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final db = LocalDatabase.instance;
  late Directory directory;
  late RecordingFirestore server;
  late SyncService sync;
  late AppState state;
  late String uid;
  var accounts = 0;
  final aligned = <String>[];

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('remote_profile');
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

  Future<void> save({
    String name = 'Aru',
    String? major = 'CS',
    String? contact = '@aru',
    String? goal = 'Pass',
  }) => state.saveProfile(
    name: name,
    majorText: major,
    contact: contact,
    goal: goal,
  );

  // a profile the server already has, on a device that is offline
  setUp(() async {
    uid = 'profile${accounts++}';
    server = RecordingFirestore();
    await Storage.configureForUser(uid);
    sync = SyncService(
      firestore: server,
      connectivity: FakeConnectivity(online: false),
      isSignedIn: () => true,
    );
    await sync.start(uid: uid, deviceId: 'device');
    aligned.clear();
    state = AppState(alignName: (name, _) async => aligned.add(name));
    await save();
    await sync.pushDirty();
    expect(db.userDocOrNull!.dirty, isFalse);
  });

  tearDown(() => sync.stop());

  List<String?> onScreen() => [
    state.profileName,
    state.major,
    state.profileContact,
    state.profileGoal,
  ];

  List<String?> stored() {
    final doc = db.userDocOrNull!;
    return [doc.profileName, doc.major, doc.profileContact, doc.profileGoal];
  }

  test('texts changed offline outlive an older copy and are sent', () async {
    await save(name: 'Dana', major: 'Math', contact: '@dana', goal: 'Win');

    await state.applyRemoteProfile(_old);

    const edited = ['Dana', 'Math', '@dana', 'Win'];
    expect(onScreen(), edited);
    expect(stored(), edited);
    expect(aligned, isEmpty);
    await sync.pushDirty();
    final sent = server.writesTo('users/$uid').last.data!;
    expect(sent['profileName'], 'Dana');
    expect(sent['major'], 'Math');
    expect(sent['profileContact'], '@dana');
    expect(sent['profileGoal'], 'Win');
  });

  test('a text cleared offline stays cleared', () async {
    await save(contact: null);

    await state.applyRemoteProfile(_old);

    expect(state.profileContact, isNull);
    expect(db.userDocOrNull!.profileContact, isNull);
    await sync.pushDirty();
    expect(
      server.writesTo('users/$uid').last.data!['profileContact'],
      FieldValue.delete(),
    );
  });

  test('changes of another device arrive beside an unsent one', () async {
    await save(major: 'Math');

    await state.applyRemoteProfile({..._old, 'profileContact': '@new'});
    await state.applyRemoteProfile({..._old, 'profileContact': '@newer'});

    expect(onScreen(), ['Aru', 'Math', '@newer', 'Pass']);
    expect(stored(), ['Aru', 'Math', '@newer', 'Pass']);
    await sync.pushDirty();
    final sent = server.writesTo('users/$uid').last.data!;
    expect(sent['major'], 'Math');
    // what came from the server is not sent back over a later change
    expect(sent.containsKey('profileContact'), isFalse);
  });

  test('nothing is left to send after a change of another device', () async {
    await state.applyRemoteProfile({..._old, 'major': 'Physics'});

    expect(state.major, 'Physics');
    expect(db.userDocOrNull!.major, 'Physics');
    expect(db.userDocOrNull!.dirty, isFalse);
  });
}
