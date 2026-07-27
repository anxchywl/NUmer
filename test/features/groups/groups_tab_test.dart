import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart' hide group;
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/groups/data/join_failure.dart';

import 'groups_harness.dart';

FakeGroups _outside() => FakeGroups()
  ..memberships.value = []
  ..publicGroups.value = [
    aGroup(id: 'a', name: 'SEDS', visibility: GroupVisibility.public),
    aGroup(id: 'b', name: 'Library', visibility: GroupVisibility.public),
  ];

Future<void> _wait(WidgetTester tester) =>
    tester.pump(const Duration(seconds: 6));

void main() {
  for (final (role, owner, label) in [
    (GroupRole.admin, 'me', 'Owner'),
    (GroupRole.admin, 'aru', 'Admin'),
    (GroupRole.member, 'aru', 'Member'),
  ]) {
    testWidgets('the tile names the role $label', (tester) async {
      final groups = FakeGroups()
        ..memberships.value = [membership(role: role)]
        ..theGroup.value = aGroup(createdBy: owner);
      rankAll(groups, [student('me', 5), student('aru', 5, name: 'Aru')]);
      await pumpGroups(tester, groups);

      expect(find.text('Calc study squad'), findsOneWidget);
      expect(find.text(label), findsOneWidget);
    });
  }

  testWidgets('alone in a private group the code can be copied', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    final groups = FakeGroups()..theGroup.value = aGroup(memberCount: 1);
    rankAll(groups, [student('me', 0)]);
    await pumpGroups(tester, groups);

    await tester.tap(find.text('CALC2026'));
    await tester.pump();
    expect(copied, 'CALC2026');
    expect(find.text('Copied'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Copy'), findsOneWidget);
  });

  testWidgets('alone without a readable code the tile opens the settings', (
    tester,
  ) async {
    final groups = FakeGroups()
      ..theGroup.value = aGroup(memberCount: 1)
      ..code = null;
    rankAll(groups, [student('me', 0)]);
    await pumpGroups(tester, groups);

    await tester.tap(find.text('Nobody else is here yet'));
    await settle(tester);
    expect(find.byType(ManageGroupScreen), findsOneWidget);
  });

  testWidgets('members who have not studied yet are not nobody', (
    tester,
  ) async {
    final groups = FakeGroups()..theGroup.value = aGroup(memberCount: 4);
    rankAll(groups, [student('me', 0)]);
    await pumpGroups(tester, groups);

    expect(find.text('CALC2026'), findsNothing);
    expect(find.text('Nobody else is here yet'), findsNothing);
  });

  testWidgets('an unknown membership is not shown as no group', (tester) async {
    final groups = FakeGroups()..memberships.value = null;
    await pumpGroups(tester, groups);
    expect(find.text('You are not in a group yet'), findsNothing);

    groups.memberships.value = [];
    await settle(tester);
    expect(find.text('You are not in a group yet'), findsOneWidget);
  });

  testWidgets('your row before the server lists you has your name', (
    tester,
  ) async {
    final groups = FakeGroups();
    rankAll(groups, [student('aru', 0), student('zar', 0)]);
    await pumpGroups(tester, groups);
    // first among equals, where the server will put it too
    final you = tester.getCenter(find.text('You'));
    expect(you.dx, closeTo(195, 1));

    await tester.tap(find.text('You'));
    await settle(tester);
    expect(find.text('Anuar S'), findsOneWidget);
  });

  testWidgets('nobody is added under a full leaderboard', (tester) async {
    final groups = FakeGroups();
    rankAll(groups, [for (var i = 0; i < 100; i++) student('m$i', 100)]);
    await pumpGroups(tester, groups);
    expect(find.text('You', skipOffstage: false), findsNothing);
  });

  testWidgets('one join runs at a time and shows a spinner', (tester) async {
    final groups = _outside()..answer = Completer();
    await pumpGroups(tester, groups);

    await tester.tap(find.text('Join group').first);
    await tester.pump();
    await tester.tap(find.text('Join group').last);
    await tester.pump();

    expect(groups.calls, ['join a']);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    // the membership is here before the answer of the call
    groups.memberships.value = [membership(role: GroupRole.member)];
    await settle(tester);
    groups.answer!.complete();
    await settle(tester);
    expect(find.text('Calc study squad'), findsOneWidget);
    expect(find.text('You joined the group'), findsOneWidget);
    await _wait(tester);
  });

  testWidgets('a wrong code says so and lets you try again', (tester) async {
    final groups = _outside()
      ..publicGroups.value = [aGroup(id: 'p', name: 'Algebra')]
      ..failure = const JoinFailed('Incorrect join code.');
    await pumpGroups(tester, groups);

    await tester.tap(find.text('Join group'));
    await settle(tester);
    // nothing to send yet
    await tester.tap(find.text('Join group').last);
    await tester.pump();
    expect(groups.calls, isEmpty);

    await tester.enterText(find.byType(TextField).last, 'WRONG 123!');
    await tester.pump();
    await tester.tap(find.text('Join group').last);
    await settle(tester);

    expect(groups.calls, ['join p WRONG123']);
    expect(find.text('This code does not work'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await _wait(tester);
  });

  testWidgets('signing out and in again shows the new account', (tester) async {
    final groups = FakeGroups();
    rankAll(groups, board());
    final auth = await pumpGroups(tester, groups);

    auth.switchTo(null);
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Calc study squad'), findsNothing);

    groups.memberships.value = [];
    auth.switchTo('other');
    await settle(tester);
    expect(find.text('You are not in a group yet'), findsOneWidget);
  });

  testWidgets('being removed brings back the way to join', (tester) async {
    final groups = FakeGroups();
    rankAll(groups, board());
    await pumpGroups(tester, groups);

    groups.memberships.value = [];
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Create group'), findsOneWidget);
  });

  testWidgets('memberships that fail can be read again', (tester) async {
    final groups = FakeGroups()..memberships.error = StateError('offline');
    await pumpGroups(tester, groups);
    expect(find.textContaining('offline'), findsNothing);

    groups.memberships.error = null;
    await tester.tap(find.text('Retry'));
    await settle(tester);
    expect(find.text('Calc study squad'), findsOneWidget);
  });

  testWidgets('the member sheet shows courses, at most 80% high', (
    tester,
  ) async {
    final groups = FakeGroups();
    rankAll(groups, board());
    groups.memberStats = MemberSubjectStats(
      totalSeconds: 30 * 3600,
      subjectStats: {
        for (var i = 0; i < 30; i++)
          '$i': SubjectStat(name: 'Course $i', colorValue: 0, seconds: 3600),
        'x': const SubjectStat(name: 'Untouched', colorValue: 0, seconds: 0),
      },
    );
    await pumpGroups(tester, groups);
    await tester.tap(find.text('Aruzhan'));
    await settle(tester);

    final sheet = find.byType(UserSubjectsBottomSheet);
    expect(tester.getSize(sheet).height, lessThanOrEqualTo(844 * 0.8));
    expect(find.text('Total: 30 h'), findsOneWidget);
    expect(find.text('Mathematics'), findsOneWidget);
    expect(find.text('Untouched', skipOffstage: false), findsNothing);
  });

  for (final language in ['en', 'ru', 'kk']) {
    for (final brightness in Brightness.values) {
      testWidgets('320 wide at 1.3 fits in $language, ${brightness.name}', (
        tester,
      ) async {
        for (final groups in [FakeGroups(), _outside()]) {
          rankAll(groups, board());
          await pumpGroups(
            tester,
            groups,
            size: const Size(320, 2000),
            textScale: 1.3,
            language: language,
            brightness: brightness,
          );
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
        }
      });
    }
  }
}
