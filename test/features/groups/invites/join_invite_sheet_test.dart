import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/links/invite_inbox.dart';
import 'package:numer_app/features/groups/data/join_failure.dart';
import 'package:numer_app/features/groups/groups.dart';

import '../groups_harness.dart';

InvitedGroup _group({bool isMember = false, String description = ''}) =>
    InvitedGroup(
      name: 'Chess club',
      description: description,
      memberCount: 1,
      isPublic: true,
      isMember: isMember,
    );

Future<List<InviteOutcome?>> _open(
  WidgetTester tester,
  FakeInvites invites, {
  Size size = const Size(390, 844),
  double textScale = 1,
  String language = 'en',
  VoidCallback? onLateJoin,
}) async {
  final outcomes = <InviteOutcome?>[];
  await pumpGroups(
    tester,
    FakeGroups(),
    invites: invites,
    size: size,
    textScale: textScale,
    language: language,
    home: Builder(
      builder: (context) => TextButton(
        onPressed: () async => outcomes.add(
          await showJoinInviteSheet(
            context,
            'k7Qm2XpA',
            onLateJoin: onLateJoin,
          ),
        ),
        child: const Text('under'),
      ),
    ),
  );
  await tester.tap(find.text('under'));
  await settle(tester);
  return outcomes;
}

void main() {
  tearDown(InviteInbox.instance.clear);

  testWidgets('shows the group, then joins once', (tester) async {
    final invites = FakeInvites();
    final outcomes = await _open(tester, invites);
    expect(find.text('Calc study squad'), findsOneWidget);
    expect(find.text('Private group · 6 members'), findsOneWidget);
    expect(find.textContaining('will see your profile'), findsOneWidget);

    invites.answer = Completer();
    await tester.tap(find.text('Join group'));
    await tester.pump();
    await tester.tap(find.byType(CircularProgressIndicator));
    await tester.pump();
    expect(invites.calls, ['preview k7Qm2XpA', 'join k7Qm2XpA']);
    invites.answer!.complete();
    await settle(tester);
    expect(outcomes, [InviteOutcome.joined]);
    expect(find.byType(JoinInviteSheet), findsNothing);
  });

  testWidgets('a join that ends after closing is still told', (tester) async {
    final invites = FakeInvites();
    var late = 0;
    final outcomes = await _open(tester, invites, onLateJoin: () => late++);
    invites.answer = Completer();
    await tester.tap(find.text('Join group'));
    await tester.pump();
    await tester.tapAt(const Offset(200, 40));
    await settle(tester);
    expect(find.byType(JoinInviteSheet), findsNothing);
    invites.answer!.complete();
    await settle(tester);
    expect(late, 1);
    expect(outcomes, [null]);
  });

  testWidgets('a member opens the group without joining', (tester) async {
    final invites = FakeInvites()..group = _group(isMember: true);
    final outcomes = await _open(tester, invites);
    expect(find.text('You are already in this group'), findsOneWidget);
    await tester.tap(find.text('Open group'));
    await settle(tester);
    expect(invites.calls, ['preview k7Qm2XpA']);
    expect(outcomes, [InviteOutcome.alreadyIn]);
  });

  testWidgets('a dead link says so and closes', (tester) async {
    final outcomes = await _open(
      tester,
      FakeInvites()..failure = const InviteGone(),
    );
    expect(find.text('This link no longer works'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await settle(tester);
    expect(outcomes, [null]);
  });

  testWidgets('a link that ends while the sheet is open says so', (
    tester,
  ) async {
    final invites = FakeInvites();
    await _open(tester, invites);
    invites.failure = const InviteGone();
    await tester.tap(find.text('Join group'));
    await settle(tester);
    expect(find.text('This link no longer works'), findsOneWidget);
    expect(find.text('Join group'), findsNothing);
  });

  testWidgets('no network can be tried again, before and at joining', (
    tester,
  ) async {
    final invites = FakeInvites()..failure = const JoinFailed('unavailable');
    await _open(tester, invites);
    expect(find.text('Could not open the invite'), findsOneWidget);
    invites.failure = null;
    await tester.tap(find.text('Retry'));
    await settle(tester);

    invites.failure = const JoinLimitReached();
    await tester.tap(find.text('Join group'));
    await settle(tester);
    expect(find.textContaining('up to 10 groups a day'), findsOneWidget);
    expect(find.text('Join group'), findsOneWidget);
  });

  testWidgets('another link takes the place of this one', (tester) async {
    final invites = FakeInvites();
    await _open(tester, invites);
    invites.group = _group();
    InviteInbox.instance.add('2ndLinkk');
    await settle(tester);
    expect(find.text('Chess club'), findsOneWidget);
    expect(find.byType(JoinInviteSheet), findsOneWidget);
    await tester.tap(find.text('Join group'));
    await settle(tester);
    expect(invites.calls.last, 'join 2ndLinkk');
  });

  for (final language in ['en', 'ru', 'kk']) {
    testWidgets('fits 320 wide at 1.3 in $language', (tester) async {
      await _open(
        tester,
        FakeInvites()
          ..group = _group(description: 'A long line about the group' * 3),
        size: const Size(320, 568),
        textScale: 1.3,
        language: language,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
