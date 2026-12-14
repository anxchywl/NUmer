import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/entities/entities.dart';
import 'package:numer_app/core/data/sync/user_sync.dart';

void main() {
  final doc = LocalUserDoc(id: 'u', uid: 'u', updatedAtMs: 1, avatarIndex: 2);

  test('an unrelated push keeps an image an older version left', () {
    final payload = userToRemote(doc);

    expect(payload.containsKey('avatarImageBase64'), isFalse);
    expect(payload.containsKey('profileAvatarImageBase64'), isFalse);
  });

  test('a newly chosen avatar deletes the old image', () {
    final payload = userToRemote(
      doc,
      flags: (replacesImage: true, stampsTerms: false),
    );

    expect(payload['avatarImageBase64'], isA<FieldValue>());
    expect(payload['profileAvatarImageBase64'], isA<FieldValue>());
  });

  group('per-field push', () {
    final accepted = Timestamp.fromMillisecondsSinceEpoch(1000);
    final server = {
      'profileName': 'Aru',
      'major': 'Physics',
      'termsVersion': 1,
      'termsAcceptedAt': accepted,
    };
    final base = userFingerprints(server);

    test('a terms acceptance made here is sent and nothing else', () {
      final local = {
        ...server,
        'termsVersion': 2,
        'termsAcceptedAt': Timestamp.fromMillisecondsSinceEpoch(2000),
      };

      expect(changedUserFields(local, base).keys.toSet(), {
        'termsVersion',
        'termsAcceptedAt',
      });
    });

    test('an unchanged acceptance time is not sent again', () {
      final local = {
        ...server,
        'termsAcceptedAt': Timestamp.fromMillisecondsSinceEpoch(1000),
      };

      expect(changedUserFields(local, base), isEmpty);
    });

    test('a merge keeps the local acceptance over the server fields', () {
      final local = {...server, 'termsVersion': 2};
      final remote = {...server, 'major': 'CS'};

      final merged = mergeLocalUserEdits(remote, local, base);

      expect(merged['termsVersion'], 2);
      expect(merged['major'], 'CS');
    });
  });
}
