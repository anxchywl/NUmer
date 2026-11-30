import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/groups/data/member_nudges.dart';

import 'fake_store.dart';

void main() {
  test(
    'one listener serves the board, whatever group a nudge was in',
    () async {
      final store = FakeStore();
      final nudges = MemberNudges(store, 'me');
      final heard = <String, List<DateTime?>>{'aru': [], 'tim': []};
      final subscriptions = [
        for (final MapEntry(:key, :value) in heard.entries)
          nudges.watch(key).listen(value.add),
      ];
      await pumpEventQueue();
      final query = store.opened.single;
      expect(query.path, 'users/me/nudgeCooldowns');

      final early = DateTime(2026, 11, 28, 12);
      final late = DateTime(2026, 11, 28, 12, 30);
      Json cooldown(String member, DateTime? at) => {
        'targetUserId': member,
        'lastNudgeAt': at == null ? null : Timestamp.fromDate(at),
      };
      query.show({
        'g1-aru': cooldown('aru', late),
        'g2-aru': cooldown('aru', early),
        'g1-tim': cooldown('tim', null),
      });
      await pumpEventQueue();
      expect(heard, {
        'aru': [late],
        'tim': [null],
      });

      final next = <DateTime?>[];
      subscriptions.add(nudges.watch('aru').listen(next.add));
      await pumpEventQueue();
      expect(next, [late]);
      expect(store.opened, hasLength(1));

      for (final subscription in subscriptions) {
        await subscription.cancel();
      }
      expect(query.answers.hasListener, isFalse);
    },
  );
}
