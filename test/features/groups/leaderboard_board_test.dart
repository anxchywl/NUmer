import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/groups/data/member_ranking.dart';
import 'package:numer_app/features/groups/widgets/leaderboard/leaderboard_place.dart';
import 'package:numer_app/features/groups/widgets/leaderboard/member_avatar.dart';
import 'package:numer_app/features/groups/widgets/leaderboard/place_parts.dart';
import 'package:numer_app/features/groups/widgets/leaderboard/studying_light.dart';

import 'groups_harness.dart';

Finder _place(String id) => find.byKey(ValueKey(id));

Future<FakeGroups> _pump(
  WidgetTester tester,
  List<MemberStudyData> members, {
  bool reduceMotion = true,
}) async {
  final groups = FakeGroups();
  rankAll(groups, members);
  await pumpGroups(tester, groups, reduceMotion: reduceMotion);
  return groups;
}

void main() {
  for (final count in [1, 2, 3, 4, 50]) {
    testWidgets('$count members stand on the podium and in rows', (
      tester,
    ) async {
      await _pump(tester, [
        student('me', 1000),
        for (var i = 1; i < count; i++) student('m$i', 1000 - i),
      ]);

      expect(tester.takeException(), isNull);
      expect(
        find.byType(LeaderboardPlace, skipOffstage: false),
        findsNWidgets(count),
      );
      expect(
        find.byType(PlaceRow, skipOffstage: false),
        findsNWidgets(count > 3 ? count - 3 : 0),
      );
    });
  }

  testWidgets('somebody studying has a light on the podium, a dot in a row', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, board());

    expect(
      find.descendant(of: _place('aru'), matching: find.byType(StudyingLight)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _place('aru'), matching: find.byType(StudyingDot)),
      findsNothing,
    );
    expect(
      find.descendant(of: _place('ali'), matching: find.byType(StudyingDot)),
      findsOneWidget,
    );
    expect(find.byType(StudyingLight), findsOneWidget);
    expect(
      find.bySemanticsLabel('Place 1, Aruzhan, 11 h 20 min, studying now'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Place 3, Timur, 2 h 5 min'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the light breathes, and stands still with reduce motion', (
    tester,
  ) async {
    double opacity() => tester
        .widget<FadeTransition>(
          find
              .descendant(
                of: find.byType(StudyingLight),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;

    await _pump(tester, board(), reduceMotion: false);
    final seen = <double>{};
    for (var i = 0; i < 6; i++) {
      seen.add(opacity());
      await tester.pump(const Duration(milliseconds: 230));
    }
    expect(seen.length, greaterThan(3));

    await _pump(tester, board());
    seen.clear();
    for (var i = 0; i < 6; i++) {
      seen.add(opacity());
      await tester.pump(const Duration(milliseconds: 230));
    }
    expect(seen, {1.0});
  });

  testWidgets('the light goes out when the session runs out', (tester) async {
    await _pump(tester, [
      student(
        'aru',
        20,
        isStudying: true,
        activeSession: {
          'expectedEndUtc': timestampIn(const Duration(seconds: 2)),
        },
      ),
      student('me', 10),
    ]);
    expect(find.byType(StudyingLight), findsOneWidget);

    // the end is compared with the real clock, the timer with the test's
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 2100)),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(StudyingLight), findsNothing);
  });

  testWidgets('a new ranking walks members to their places', (tester) async {
    final groups = await _pump(tester, [
      student('me', 50),
      student('a', 40),
      student('b', 30),
      student('c', 20),
    ], reduceMotion: false);
    final before = tester.getCenter(_place('c'));

    rankAll(groups, [
      student('c', 90),
      student('me', 50),
      student('a', 40),
      student('b', 30),
    ]);
    // the ranking arrives in one frame and the walk starts in the next
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final between = tester.getCenter(_place('c'));
    await settle(tester);
    final after = tester.getCenter(_place('c'));

    expect(between.dy, lessThan(before.dy));
    expect(between.dy, greaterThan(after.dy));
  });

  testWidgets('you stand last until the server lists you', (tester) async {
    await _pump(tester, [student('aru', 20)]);

    expect(find.text('You'), findsOneWidget);
    expect(find.text('Nobody else is here yet'), findsNothing);
  });

  testWidgets('missing and long names keep the board whole', (tester) async {
    await _pump(tester, [
      student('a', 90, name: 'Aleksandr Konstantinopolsky the Second'),
      student('b', 80, name: ''),
      student('me', 70),
      student('c', 60, name: 'Bartholomew Montgomery Featherstonehaugh'),
    ]);

    expect(tester.takeException(), isNull);
    expect(find.text('Member'), findsOneWidget);
  });

  testWidgets('a finger beside the first place keeps its target at 320', (
    tester,
  ) async {
    final groups = FakeGroups();
    rankAll(groups, [student('a', 9), student('b', 8), student('me', 7)]);
    await pumpGroups(tester, groups, size: const Size(320, 700));
    final finger = tester.getRect(
      find.descendant(of: _place('b'), matching: find.byType(NudgeButton)),
    );

    await tester.tapAt(finger.centerRight - const Offset(1, 0));
    await settle(tester);
    expect(groups.calls, ['nudge b']);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('the picture stays when the light comes on', (tester) async {
    final groups = await _pump(tester, board(studying: {}));
    Finder picture() =>
        find.descendant(of: _place('aru'), matching: find.byType(MemberAvatar));
    final before = tester.state(picture());
    rankAll(groups, board());
    await settle(tester);

    expect(find.byType(StudyingLight), findsOneWidget);
    expect(tester.state(picture()), same(before));
  });

  test('equal times keep one order with you first', () {
    List<String> ids(List<String> from) => [
      for (final member in rankMembers([
        for (final id in from) student(id, 0),
      ], 'me'))
        member.userId,
    ];

    expect(ids(['c', 'me', 'a']), ['me', 'a', 'c']);
    expect(ids(['a', 'c', 'me']), ['me', 'a', 'c']);
  });

  testWidgets('a failed board can be retried by hand', (tester) async {
    final groups = FakeGroups();
    final today = groups.ranking[StatisticsPeriod.today]!
      ..error = StateError('offline');
    await pumpGroups(tester, groups);
    expect(find.text('Could not load the leaderboard.'), findsOneWidget);

    today.error = null;
    today.value = [student('me', 5)];
    await tester.tap(find.text('Retry'));
    await settle(tester);
    expect(find.text('5 min'), findsOneWidget);
  });
}
