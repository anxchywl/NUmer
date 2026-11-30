import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart' hide group;
import 'package:numer_app/features/groups/data/group_search.dart';

import 'fake_store.dart';

Json _named(String name) => {'name': name, 'visibility': 'public'};

void main() {
  late FakeStore store;
  late List<Object> heard;

  Future<void> search(String typed) async {
    store = FakeStore();
    heard = [];
    final subscription = searchPublicGroups(store.collection('groups'), typed)
        .listen(
          (groups) => heard.add([for (final group in groups) group.name]),
          onError: heard.add,
        );
    addTearDown(subscription.cancel);
    await pumpEventQueue();
  }

  test('asks for the words in lower case and for the start as typed', () async {
    await search('  Linear ALG!');
    final [byWord, byStart] = store.opened;
    expect(byWord.filters, {
      'visibility': 'public',
      'searchTerms': 'linear alg',
    });
    expect(byStart.filters['startAt'], '  Linear ALG!');
  });

  test('both answers together, once and by name', () async {
    await search('al');
    final [byWord, byStart] = store.opened;
    byWord.show({'1': _named('Linear Algebra'), '2': _named('algo')});
    await pumpEventQueue();
    expect(heard, isEmpty);

    byStart.show({'2': _named('algo'), '3': _named('also old')});
    await pumpEventQueue();
    expect(heard, [
      ['algo', 'also old', 'Linear Algebra'],
    ]);
  });

  test('a longer text than the server keeps is compared here', () async {
    await search('Introduction to algorithms two');
    final [byWord, byStart] = store.opened;
    expect(byWord.filters['searchTerms'], 'introduction to algorith');
    byStart.show({});
    byWord.show({
      '1': _named('Introduction to algorithms one'),
      '2': _named('Introduction to algorithms two'),
    });
    await pumpEventQueue();
    expect(heard, [
      ['Introduction to algorithms two'],
    ]);
  });

  test('a missing index leaves the search by the start', () async {
    await search('al');
    final [byWord, byStart] = store.opened;
    byWord.answers.addError(
      FirebaseException(plugin: 'firestore', code: 'failed-precondition'),
    );
    byStart.show({'2': _named('algo')});
    await pumpEventQueue();
    expect(heard, [
      ['algo'],
    ]);
  });

  test('another failure is told', () async {
    await search('al');
    store.opened.first.answers.addError(
      FirebaseException(plugin: 'firestore', code: 'unavailable'),
    );
    await pumpEventQueue();
    expect(heard.single, isA<FirebaseException>());
  });
}
