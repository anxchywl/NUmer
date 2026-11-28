import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:numer_app/core/notifications/push_taps.dart';
import 'package:numer_app/core/observability/crash_reporter.dart';
import 'nudge_title.dart';

StreamSubscription<QuerySnapshot<Map<String, dynamic>>> listenForPendingNudges(
  FirebaseFirestore firestore,
  String uid,
  CrashReporter crash,
) {
  return firestore
      .collection('nudges')
      .where('receiverId', isEqualTo: uid)
      .where('status', isEqualTo: 'pending')
      .snapshots()
      .listen(
        (snapshot) async {
          for (var change in snapshot.docChanges) {
            if (change.type == DocumentChangeType.added) {
              final data = change.doc.data();
              if (data == null) continue;

              final title =
                  data['title'] as String? ?? await fallbackNudgeTitle();
              final body = data['body'] as String? ?? '';

              if (body.isNotEmpty) {
                showNudge(
                  title,
                  body,
                  uid: uid,
                  notificationId: data['notificationId'],
                );
              }

              // offline the update is acknowledged late or fails, delivery is shown already
              unawaited(
                change.doc.reference
                    .update({'status': 'delivered'})
                    .catchError(
                      (Object error, StackTrace stack) =>
                          crash.recordError(error, stack),
                      test: (e) => e is FirebaseException,
                    ),
              );
            }
          }
        },
        onError: (Object error, StackTrace stack) =>
            crash.recordError(error, stack),
      );
}
