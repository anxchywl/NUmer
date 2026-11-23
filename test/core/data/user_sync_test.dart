import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/entities.dart';
import 'package:numer_app/core/data/user_sync.dart';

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
}
