import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:numer_app/features/groups/models/group.dart';

const _patience = Duration(seconds: 15);

// null once the server says that it is gone, a cache without it proves nothing
Stream<Group?> knownGroup(DocumentReference<Map<String, dynamic>> group) =>
    Stream.multi((listener) {
      final patience = Timer(
        _patience,
        () => listener.addError(TimeoutException('No answer', _patience)),
      );
      final subscription = group
          .snapshots(includeMetadataChanges: true)
          .listen(
            (doc) {
              if (!doc.exists && doc.metadata.isFromCache) return;
              patience.cancel();
              listener.add(doc.exists ? Group.fromDoc(doc) : null);
            },
            onError: (Object error, StackTrace stack) {
              patience.cancel();
              listener.addError(error, stack);
            },
            onDone: listener.close,
          );
      listener.onCancel = () {
        patience.cancel();
        return subscription.cancel();
      };
    });
