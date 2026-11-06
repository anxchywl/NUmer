import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/auth/data/profile_document.dart';

import '../../core/data/recording_firestore.dart';
import 'auth_preparation_fakes.dart';

const _path = 'users/u1';

void main() {
  late RecordingFirestore server;

  setUp(() => server = RecordingFirestore());

  Future<Map<String, dynamic>> written() async {
    await ensureProfileDocument(server, FakeUser('u1'));
    return {for (final write in server.writesTo(_path)) ...?write.data};
  }

  test('a new account is marked for its setup', () async {
    final data = await written();

    expect(data['setupPending'], isTrue);
    expect(data['profileName'], 'Aru');
    expect(data['profileComplete'], isFalse);
  });

  test('a new account whose device claim came first is marked too', () async {
    server.docs[_path] = {
      'activeSession': {'deviceId': 'd1'},
      'appBuild': 40,
      'groupIds': ['g1'],
    };

    final data = await written();

    expect(data['setupPending'], isTrue);
    expect(data['email'], 'a@x.test');
    expect(data.containsKey('groupIds'), isFalse);
    // the claim stays on the server
    expect(server.writesTo(_path).every((write) => write.merge), isTrue);
  });

  test('an account of an older version is never marked', () async {
    for (final existing in <Map<String, dynamic>>[
      {'profileName': 'Aru', 'profileComplete': false, 'isNewUser': true},
      {'profileName': 'Aru', 'profileComplete': true},
      {'email': 'a@x.test'},
      {'createdAt': 1},
      {'onboardingCompleted': true},
    ]) {
      server = RecordingFirestore()..docs[_path] = existing;
      expect((await written()).containsKey('setupPending'), isFalse);
    }
  });

  test('an answer from the device does not make an account new', () async {
    server.cached.add(_path);
    expect(await written(), isEmpty);

    server.docs[_path] = {'appBuild': 40};
    expect(await written(), isEmpty);
  });
}
