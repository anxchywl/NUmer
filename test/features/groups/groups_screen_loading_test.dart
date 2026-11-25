import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/groups/widgets/find_group_sheet.dart';
import 'package:numer_app/features/groups/widgets/group_section.dart';
import 'package:numer_app/features/groups/widgets/group_skeleton.dart';
import 'package:numer_app/features/groups/widgets/leaderboard/leaderboard_board.dart';
import 'package:numer_app/features/groups/widgets/leaderboard/leaderboard_place.dart';
import 'package:numer_app/features/groups/widgets/leaderboard/leaderboard_skeleton.dart';
import 'package:numer_app/features/groups/widgets/manage/manage_group_skeleton.dart';
import 'package:numer_app/features/groups/widgets/public_group_row.dart';
import 'package:numer_ui/numer_ui.dart';

import 'groups_harness.dart';

// the wide letters of the test font would wrap
const _narrow = 0.4;

const _phones = [Size(390, 844), Size(320, 640)];

// each stream answers only when the test lets it
class _Waiting extends FakeGroups {
  final memberships_ = StreamController<List<GroupMembership>?>();
  final group_ = StreamController<Group?>.broadcast();
  final statistics_ = StreamController<GroupStatistics>.broadcast();
  final people_ = StreamController<List<GroupMember>>.broadcast();
  final found_ = StreamController<List<Group>>.broadcast();

  @override
  Stream<List<GroupMembership>?> watchKnownMemberships(String userId) =>
      memberships_.stream;

  @override
  Stream<Group?> watchGroup(String groupId) => group_.stream;

  @override
  Stream<GroupStatistics> watchGroupStatistics(
    String groupId,
    StatisticsPeriod period,
  ) => statistics_.stream;

  @override
  Stream<List<GroupMember>> watchGroupMembers(String groupId) => people_.stream;

  @override
  Stream<List<Group>> watchPublicGroups() => found_.stream;

  void rank() => statistics_.add(
    GroupStatistics(
      groupId: 'g1',
      members: board(),
      periodStart: DateTime(2026),
      periodEnd: DateTime(2026),
    ),
  );
}

// the first shape on the page is seen
bool _isSeen(WidgetTester tester) =>
    tester
        .widget<FadeTransition>(
          find
              .descendant(
                of: find.byType(NumerSkeletonShape),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value >
    0;

void main() {
  testWidgets('the tab keeps its room and is seen after 300 ms', (
    tester,
  ) async {
    await pumpGroups(tester, _Waiting(), isSettled: false);
    expect(find.byTooltip('Settings'), findsOneWidget);
    expect(find.byType(GroupSkeleton), findsOneWidget);
    final height = tester.getSize(find.byType(GroupSkeleton)).height;
    await tester.pump(const Duration(milliseconds: 299));
    expect(_isSeen(tester), isFalse);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(NumerMotion.base);
    expect(_isSeen(tester), isTrue);
    expect(tester.getSize(find.byType(GroupSkeleton)).height, height);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  for (final phone in _phones) {
    testWidgets('a board stays in place at ${phone.width}', (tester) async {
      final groups = _Waiting();
      await pumpGroups(tester, groups, size: phone);
      final switchTop = tester.getTopLeft(find.byType(NumerModeSwitch));
      final waiting = tester.getRect(find.byType(LeaderboardSkeleton));

      groups.memberships_.add([membership()]);
      await settle(tester);
      expect(_isSeen(tester), isTrue);
      groups.group_.add(aGroup());
      await settle(tester);
      expect(find.byType(LeaderboardSkeleton), findsOneWidget);
      expect(tester.getTopLeft(find.byType(NumerModeSwitch)), switchTop);
      expect(tester.getRect(find.byType(LeaderboardSkeleton)), waiting);

      groups.rank();
      await settle(tester);
      expect(find.byType(LeaderboardSkeleton), findsNothing);
      expect(find.byType(LeaderboardPlace), findsNWidgets(6));
      expect(tester.getRect(find.byType(LeaderboardBoard)), waiting);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a further group keeps the row of its name', (tester) async {
    final groups = _Waiting();
    await pumpGroups(tester, groups);
    groups.memberships_.add([membership(), membership(groupId: 'g2')]);
    await settle(tester);
    expect(find.byType(GroupTitleSkeleton), findsOneWidget);
    final waiting = tester.getRect(find.byType(GroupTitleSkeleton));
    groups.group_.add(aGroup());
    await settle(tester);
    final row = find.ancestor(
      of: find.byType(GroupTitle).last,
      matching: find.byType(Row),
    );
    expect(tester.getRect(row.first), waiting);
  });

  testWidgets('found groups come in the rows that were kept for them', (
    tester,
  ) async {
    final groups = _Waiting();
    await pumpGroups(
      tester,
      groups,
      textScale: _narrow,
      home: opener((context) => unawaited(showFindGroupSheet(context))),
    );
    await tester.tap(find.text('open'));
    await settle(tester);
    final rows = find.byType(PublicGroupRowSkeleton);
    expect(rows, findsNWidgets(3));
    final waiting = [for (var i = 0; i < 3; i++) tester.getRect(rows.at(i))];
    groups.found_.add([
      for (final id in 'abc'.split('')) aGroup(id: id, description: ''),
    ]);
    await settle(tester);
    final found = find.byType(PublicGroupRow);
    expect([for (var i = 0; i < 3; i++) tester.getRect(found.at(i))], waiting);
  });

  testWidgets('the owner sees the form before the group is read', (
    tester,
  ) async {
    final groups = _Waiting();
    await pumpGroups(
      tester,
      groups,
      home: ManageGroupScreen(groupId: 'g1', known: aGroup()),
    );
    expect(find.byType(ManageGroupSkeleton), findsOneWidget);
    expect(find.byType(NumerSkeletonSwitch), findsNWidgets(3));
    final field = tester.getBottomRight(find.byType(NumerSkeletonField).last);
    final members = tester.getTopLeft(find.byType(MemberTileSkeleton).first);
    groups.group_.add(aGroup());
    await settle(tester);
    expect(find.byType(ManageGroupSkeleton), findsNothing);
    expect(tester.getBottomRight(find.byType(NumerFormField).last), field);
    // the members themselves are still read, in the same place
    expect(
      tester.getTopLeft(find.byType(MemberTileSkeleton).first),
      within(distance: 1, from: members),
    );
    groups.people_.add([groupMember('me', GroupRole.admin)]);
    await settle(tester);
    expect(find.byType(MemberTileSkeleton), findsNothing);
    expect(
      tester.getTopLeft(find.byType(UserProfileTile).first),
      within(distance: 1, from: members),
    );
  });

  testWidgets('a member keeps the row before the profile is read', (
    tester,
  ) async {
    final source = _SlowProfiles();
    await pumpGroups(
      tester,
      FakeGroups(),
      profileSource: source,
      home: const Material(
        child: UserProfileTile(userId: 'aru', label: 'You'),
      ),
    );
    expect(find.text('Member'), findsNothing);
    final waiting = tester.getRect(find.byType(MemberTileSkeleton));
    source.profile.add(
      const PublicProfile(uid: 'aru', profileName: 'Aruzhan', major: 'Physics'),
    );
    await settle(tester);
    expect(find.text('Aruzhan'), findsOneWidget);
    expect(tester.getRect(find.byType(UserProfileTile)), waiting);
  });

  testWidgets('an invite keeps the sheet it opened with', (tester) async {
    final invites = FakeInvites()..answer = Completer<void>();
    await pumpGroups(
      tester,
      FakeGroups(),
      invites: invites,
      textScale: _narrow,
      home: opener((context) => unawaited(showJoinInviteSheet(context, 't'))),
    );
    await tester.tap(find.text('open'));
    await settle(tester);
    final sheet = find.byType(NumerStepMorph).last;
    expect(find.byType(NumerSkeletonShape), findsOneWidget);
    final waiting = tester.getRect(sheet);
    invites.answer!.complete();
    await settle(tester);
    expect(find.text('Calc study squad'), findsOneWidget);
    expect(tester.getRect(sheet), waiting);
  });
}

class _SlowProfiles implements PublicProfileSource {
  final profile = StreamController<PublicProfile?>();

  @override
  Stream<PublicProfile?> watch(String uid) => profile.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
