import 'dart:async';

import 'package:flutter_test/flutter_test.dart' hide group;
import 'package:numer_app/features/groups/data/group_edits.dart';
import 'package:numer_app/features/groups/models/group.dart';

import 'fake_store.dart';

void main() {
  Future<void> create(FakeStore store, String name) => writeNewGroup(
    store,
    uid: 'me',
    groupId: 'n',
    name: name,
    description: '',
    visibility: GroupVisibility.private,
  );

  test('a second try changes the group of the first', () async {
    final store = FakeStore();
    await create(store, 'First');
    expect(store.docs.keys, {
      'groups/n',
      'groups/n/members/me',
      'users/me/groupMemberships/n',
      'users/me',
    });
    final joined = store.docs['groups/n/members/me'];
    await create(store, 'Second');

    expect(store.docs, hasLength(4));
    expect(store.docs['groups/n'], containsPair('name', 'Second'));
    expect(store.docs['groups/n'], containsPair('createdBy', 'me'));
    expect(store.docs['groups/n/members/me'], same(joined));
  });

  testWidgets('without an answer creating and saving fail', (tester) async {
    final store = FakeStore()..isSilent = true;
    final failures = <Object>[];
    void fail(Object error) => failures.add(error);
    unawaited(create(store, 'First').catchError(fail));
    unawaited(
      writeGroupChanges(
        store,
        uid: 'me',
        groupId: 'n',
        name: 'Second',
      ).catchError(fail),
    );
    await tester.pump(const Duration(seconds: 14));
    expect(failures, isEmpty);
    await tester.pump(const Duration(seconds: 1));

    expect(failures, [isA<TimeoutException>(), isA<TimeoutException>()]);
    expect(store.docs, isEmpty);
  });

  test('only an admin or the owner changes the visibility', () async {
    final store = FakeStore()
      ..docs['groups/n'] = {'createdBy': 'aru'}
      ..docs['users/me/groupMemberships/n'] = {'role': 'member'};
    Future<void> open(String uid) => writeGroupChanges(
      store,
      uid: uid,
      groupId: 'n',
      visibility: GroupVisibility.public,
    );

    await expectLater(open('me'), throwsStateError);
    await expectLater(open('stranger'), throwsStateError);
    await open('aru');
    expect(store.docs['groups/n'], containsPair('visibility', 'public'));
  });
}
