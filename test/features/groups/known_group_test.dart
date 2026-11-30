// ignore_for_file: subtype_of_sealed_class
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart' hide group;
import 'package:numer_app/features/groups/data/known_group.dart';

import 'fake_store.dart';

class _Group extends FakeDocument {
  _Group() : super(FakeStore(), 'groups/g');

  final answers = StreamController<DocumentSnapshot<Json>>();

  @override
  Stream<DocumentSnapshot<Json>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) => answers.stream;
}

void main() {
  late _Group group;
  late List<Object?> heard;

  void watch() {
    group = _Group();
    heard = [];
    final subscription = knownGroup(
      group,
    ).listen((group) => heard.add(group?.name), onError: heard.add);
    addTearDown(subscription.cancel);
  }

  testWidgets('offline an unknown group is an error, not a deleted one', (
    tester,
  ) async {
    watch();
    group.answers.add(snapshotOf(null, isFromCache: true));
    await tester.pump(const Duration(seconds: 14));
    expect(heard, isEmpty);
    await tester.pump(const Duration(seconds: 1));
    expect(heard.single, isA<TimeoutException>());
  });

  testWidgets('the server says that a group is gone', (tester) async {
    watch();
    group.answers.add(snapshotOf(null, isFromCache: false));
    await tester.pump(const Duration(minutes: 1));
    expect(heard, [null]);
  });

  testWidgets('a group on the phone shows at once', (tester) async {
    watch();
    group.answers.add(snapshotOf({'name': 'Chess'}, isFromCache: true));
    await tester.pump(const Duration(minutes: 1));
    expect(heard, ['Chess']);
  });
}
