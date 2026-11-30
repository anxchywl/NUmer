import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide group;
import 'package:numer_ui/numer_ui.dart';
import 'package:numer_app/shared/widgets/pop_in.dart';
import 'package:numer_app/core/links/invite_inbox.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/groups/widgets/no_group.dart';
import 'package:numer_app/features/groups/widgets/find_group_sheet.dart';
import 'package:numer_app/features/groups/widgets/group_section.dart';
import 'package:numer_app/features/groups/widgets/join_error_text.dart';
import 'package:numer_app/features/groups/widgets/leaderboard/leaderboard_board.dart';
import 'package:numer_app/l10n/app_localizations_en.dart';

import 'groups_harness.dart';

final _en = AppLocalizationsEn();

FakeGroups _outside() => FakeGroups()
  ..memberships.value = []
  ..publicGroups.value = [
    aGroup(id: 'a', name: 'SEDS', visibility: GroupVisibility.public),
    aGroup(id: 'b', name: 'Library', visibility: GroupVisibility.public),
  ];

class _SeveralGroups extends FakeGroups {
  @override
  Stream<Group?> watchGroup(String groupId) =>
      Stream.value(aGroup(id: groupId));
}

void main() {
  testWidgets('the name of the group is the title and opens its settings', (
    tester,
  ) async {
    final groups = FakeGroups();
    rankAll(groups, board());
    await pumpGroups(tester, groups);
    expect(find.text('Groups'), findsNothing);

    await tester.tap(find.text('Calc study squad'));
    await settle(tester);
    expect(find.byType(ManageGroupScreen), findsOneWidget);
  });

  testWidgets('alone in a group the header still invites', (tester) async {
    final groups = FakeGroups()..theGroup.value = aGroup(memberCount: 1);
    rankAll(groups, [student('me', 0)]);
    await pumpGroups(tester, groups);
    expect(find.textContaining('Nobody'), findsNothing);

    await tester.tap(find.byIcon(Icons.person_add_alt_outlined));
    await settle(tester);
    expect(find.text('numer.web.app/g/k7Qm2XpA'), findsOneWidget);
  });

  testWidgets('the periods stay at the top whatever the group size', (
    tester,
  ) async {
    final groups = FakeGroups()..theGroup.value = aGroup(memberCount: 1);
    rankAll(groups, [student('me', 0)]);
    await pumpGroups(tester, groups);
    final periods = tester.getRect(find.byType(NumerModeSwitch));
    final small = tester.getRect(find.byType(LeaderboardBoard));
    expect(periods.top, lessThan(140));
    expect(small.top - periods.bottom, inInclusiveRange(24, 60));

    rankAll(groups, [for (var i = 0; i < 9; i++) student('s$i', 90 - i)]);
    await settle(tester);
    expect(tester.getRect(find.byType(NumerModeSwitch)), periods);
    expect(tester.getRect(find.byType(LeaderboardBoard)).top, small.top);
  });

  testWidgets('a second group keeps its own name and board', (tester) async {
    final groups = _SeveralGroups();
    groups.memberships.value = [membership(), membership(groupId: 'g2')];
    rankAll(groups, board());
    await pumpGroups(tester, groups);

    expect(find.byType(GroupTitle), findsNWidgets(2));
    expect(tester.takeException(), isNull);

    // the first is the title of the tab, the way to the other is to scroll
    final second = find.byType(GroupTitle, skipOffstage: false).last;
    await tester.ensureVisible(second);
    await settle(tester);
    await tester.tap(second);
    await settle(tester);
    final page = find.byType(ManageGroupScreen);
    expect(tester.widget<ManageGroupScreen>(page).groupId, 'g2');
  });

  for (final (role, visibility, mayInvite) in [
    (GroupRole.admin, GroupVisibility.private, true),
    (GroupRole.member, GroupVisibility.private, false),
    (GroupRole.member, GroupVisibility.public, true),
  ]) {
    testWidgets('a ${role.name} invites to a ${visibility.name} group: '
        '$mayInvite', (tester) async {
      final groups = FakeGroups()
        ..memberships.value = [membership(role: role)]
        ..theGroup.value = aGroup(createdBy: 'aru', visibility: visibility);
      rankAll(groups, board());
      await pumpGroups(tester, groups);
      final invite = find.byIcon(Icons.person_add_alt_outlined);
      expect(invite, mayInvite ? findsOneWidget : findsNothing);
    });
  }

  testWidgets('an invite pasted into the search opens instead', (tester) async {
    final groups = _outside();
    await pumpGroups(tester, groups);
    addTearDown(InviteInbox.instance.clear);
    await tester.tap(find.text('Find a group'));
    await settle(tester);
    await tester.enterText(
      find.byType(TextField),
      'Join us https://numer.web.app/g/k7Qm2XpA',
    );
    await settle(tester);
    expect(InviteInbox.instance.take(), 'k7Qm2XpA');
    expect(find.byType(FindGroupSheet), findsNothing);
  });

  testWidgets('an unknown membership is not shown as no group', (tester) async {
    final groups = FakeGroups()..memberships.value = null;
    await pumpGroups(tester, groups);
    expect(find.byType(NoGroup), findsNothing);

    groups.memberships.value = [];
    await settle(tester);
    expect(find.byType(NoGroup), findsOneWidget);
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

    await tester.tap(find.text('Find a group'));
    await settle(tester);
    await tester.tap(find.text('Join').first);
    await tester.pump();
    await tester.tap(find.text('Join').last);
    await tester.pump();

    expect(groups.calls, ['join a']);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    // the membership is here before the answer of the call
    groups.memberships.value = [membership(role: GroupRole.member)];
    await settle(tester);
    groups.answer!.complete();
    await settle(tester);
    expect(find.byType(FindGroupSheet), findsNothing);
    expect(find.text('Calc study squad'), findsOneWidget);
    expect(find.byType(NoGroup), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a new group is built up once the sheet has left', (
    tester,
  ) async {
    final groups = _outside();
    await pumpGroups(tester, groups, reduceMotion: false);
    await tester.tap(find.text('Find a group'));
    await settle(tester);
    await tester.tap(find.text('Join').first);
    groups.memberships.value = [membership(role: GroupRole.member)];
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    double shown() => tester
        .widget<FadeTransition>(
          find
              .descendant(
                of: find.widgetWithText(PopIn, 'Calc study squad'),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(shown(), 0);
    await settle(tester);
    await settle(tester);
    expect(find.byType(FindGroupSheet), findsNothing);
    expect(shown(), 1);
  });

  testWidgets('a group you were already in stands there at once', (
    tester,
  ) async {
    await pumpGroups(tester, FakeGroups());
    expect(find.byType(PopIn), findsNothing);
  });

  testWidgets('a join that fails says why in the sheet', (tester) async {
    final groups = _outside();
    await pumpGroups(tester, groups);
    await tester.tap(find.text('Find a group'));
    await settle(tester);
    groups.failure = Exception('offline');
    await tester.tap(find.text('Join').first);
    await settle(tester);

    expect(find.byType(FindGroupSheet), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.text(joinErrorText(_en, groups.failure!)), findsOneWidget);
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
    expect(find.byType(NoGroup), findsOneWidget);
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

  testWidgets('courses that cannot be read can be read again', (tester) async {
    final groups = FakeGroups()..memberStatsError = StateError('offline');
    rankAll(groups, board());
    await pumpGroups(tester, groups);
    await tester.tap(find.text('Aruzhan'));
    await settle(tester);
    expect(find.text('Unable to load group data'), findsOneWidget);

    groups
      ..memberStatsError = null
      ..memberStats = const MemberSubjectStats(
        totalSeconds: 3600,
        subjectStats: {
          'c': SubjectStat(name: 'Physics', colorValue: 0, seconds: 3600),
        },
      );
    await tester.tap(find.text('Retry'));
    await settle(tester);
    expect(find.text('Physics'), findsOneWidget);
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
