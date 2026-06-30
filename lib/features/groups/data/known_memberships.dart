import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:numer_app/features/groups/models/group.dart';

List<GroupMembership> membershipsIn(QuerySnapshot<Map<String, dynamic>> snap) =>
    snap.docs.map(GroupMembership.fromDoc).toList(growable: false);

// null while neither the cache nor the server can say, offline an empty answer proves nothing
Stream<List<GroupMembership>?> knownMemberships(
  Query<Map<String, dynamic>> query,
) =>
    // only a metadata change tells that the server confirmed an empty cache
    query
        .snapshots(includeMetadataChanges: true)
        .map(
          (snap) => snap.docs.isEmpty && snap.metadata.isFromCache
              ? null
              : membershipsIn(snap),
        );
