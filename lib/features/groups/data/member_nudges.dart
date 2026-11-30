import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import 'public_profile_source.dart';
import 'replay_last.dart';

const nudgeCooldown = Duration(hours: 1);

typedef _LastNudges = Map<String, DateTime>;

// nudges of one account, the server counts the hour per person whatever the group
class MemberNudges {
  MemberNudges(FirebaseFirestore firestore, this.uid)
    : _cooldowns = firestore
          .collection('users')
          .doc(uid)
          .collection('nudgeCooldowns');

  final String uid;
  final CollectionReference<Map<String, dynamic>> _cooldowns;

  _LastNudges? _last;
  StreamSubscription<_LastNudges>? _source;
  late final _answers = StreamController<_LastNudges>.broadcast(
    onListen: _open,
    onCancel: _close,
  );

  // one listener for a whole board
  Stream<DateTime?> watch(String memberId) => replayLast(
    _answers.stream,
    () => _last,
  ).map((last) => last[memberId]).distinct();

  void _open() => _source = retryOnError(_watchLast).listen((last) {
    _last = last;
    _answers.add(last);
  }, onError: _answers.addError);

  Future<void>? _close() {
    _last = null;
    return _source?.cancel();
  }

  Stream<_LastNudges> _watchLast() => _cooldowns
      .where(
        'lastNudgeAt',
        isGreaterThan: Timestamp.fromDate(
          DateTime.now().subtract(nudgeCooldown),
        ),
      )
      .snapshots()
      .map((snapshot) {
        final last = <String, DateTime>{};
        for (final doc in snapshot.docs) {
          final data = doc.data();
          // our own write comes without its server time first
          final at = (data['lastNudgeAt'] as Timestamp?)?.toDate();
          final member = data['targetUserId'] as String?;
          if (at == null || member == null) continue;
          final known = last[member];
          if (known == null || at.isAfter(known)) last[member] = at;
        }
        return last;
      });

  Future<void> send({required String groupId, required String memberId}) async {
    try {
      await FirebaseFunctions.instance.httpsCallable('sendNudge').call({
        'groupId': groupId,
        'targetUserId': memberId,
      });
    } on FirebaseFunctionsException catch (error) {
      throw StateError(error.message ?? 'Failed to send nudge');
    }
    // without it the server still refuses a nudge that is too early
    _cooldowns.doc('$groupId-$memberId').set({
      'lastNudgeAt': FieldValue.serverTimestamp(),
      'groupId': groupId,
      'targetUserId': memberId,
    }).ignore();
  }
}
