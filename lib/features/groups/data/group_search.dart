import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/group.dart';

const _found = 20;

// the server cuts its search terms here
const _maxTermLength = 24;

final _gaps = RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true);

// the way the server prepares a name, search_terms.ts in functions
String searchText(String text) =>
    text.toLowerCase().replaceAll(_gaps, ' ').trim();

// private groups are found by their invite alone
Stream<List<Group>> searchPublicGroups(
  CollectionReference<Map<String, dynamic>> groups,
  String typed,
) {
  final public = groups.where(
    'visibility',
    isEqualTo: GroupVisibility.public.label,
  );
  final text = searchText(typed);
  return _merged([
    if (text.isNotEmpty) _byWord(public, text),
    // the only answer for a group that has no search terms yet
    public
        .orderBy('name')
        .startAt([typed])
        .endAt(['$typed\uf8ff'])
        .limit(_found)
        .snapshots()
        .map(_groupsIn),
  ]);
}

List<Group> _groupsIn(QuerySnapshot<Map<String, dynamic>> snapshot) =>
    snapshot.docs.map(Group.fromDoc).toList();

Stream<List<Group>> _byWord(Query<Map<String, dynamic>> public, String text) {
  final term = String.fromCharCodes(text.runes.take(_maxTermLength)).trim();
  return public
      .where('searchTerms', arrayContains: term)
      .orderBy('name')
      .limit(_found)
      .snapshots()
      .map(
        (snapshot) => [
          for (final group in _groupsIn(snapshot))
            if (' ${searchText(group.name)}'.contains(' $text')) group,
        ],
      )
      .transform(
        StreamTransformer.fromHandlers(
          handleError: (error, stack, sink) {
            // the index can be deployed after the app
            final isUnindexed =
                error is FirebaseException &&
                error.code == 'failed-precondition';
            isUnindexed ? sink.add(const []) : sink.addError(error, stack);
          },
        ),
      );
}

// nothing until every query has answered, or "no results" would show first
Stream<List<Group>> _merged(List<Stream<List<Group>>> queries) => Stream.multi((
  listener,
) {
  final answers = List<List<Group>?>.filled(queries.length, null);
  void answer(int index, List<Group> groups) {
    answers[index] = groups;
    if (answers.contains(null)) return;
    final all = {
      for (final group in answers.expand((found) => found!)) group.id: group,
    };
    final byName = all.values.toList()
      ..sort((a, b) => searchText(a.name).compareTo(searchText(b.name)));
    listener.add(byName.take(_found).toList());
  }

  final subscriptions = [
    for (final (index, query) in queries.indexed)
      query.listen(
        (groups) => answer(index, groups),
        onError: listener.addError,
      ),
  ];
  listener.onCancel = () =>
      Future.wait([for (final open in subscriptions) open.cancel()]);
});
