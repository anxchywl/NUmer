import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/home/faces/group/group_face.dart';
import 'package:numer_app/features/home/faces/group/group_face_data.dart';
import 'package:numer_app/features/home/faces/group/group_face_view.dart';
import 'package:numer_app/features/home/faces/group/nudge_button.dart';
import 'package:numer_app/features/home/grid/home_widget.dart';
import 'package:provider/provider.dart';

import '../home_fakes.dart';
import 'face_fit_harness.dart';
import 'group_fakes.dart';

final _members = [
  member('Aruzhan', 490),
  member('u1', 400),
  member('Daniyar', 300),
  member('Zarina', 0, lastStudyDate: '2020-01-01'),
];

Future<void> _pump(
  WidgetTester tester,
  FakeGroups groups, {
  HomeWidgetSize size = HomeWidgetSize.large,
  bool reduceMotion = false,
  VoidCallback? onOpen,
}) => pumpFace(
  tester,
  GroupFace(size: size, onOpen: onOpen ?? () {}),
  reduceMotion: reduceMotion,
  providers: [
    Provider<GroupService>.value(value: groups),
    ChangeNotifierProvider<AuthController>(create: (_) => FakeAuth()),
  ],
);

Future<void> _answer(
  WidgetTester tester,
  FakeGroups groups, {
  List<String> ids = const ['g1', 'g2'],
}) async {
  groups.memberships.add([for (final id in ids) membership(id)]);
  await tester.pump();
  await tester.pump();
  groups.stats.add(statistics(_members));
  await tester.pump();
  await tester.pump();
}

bool _nudged(WidgetTester tester) =>
    tester.widget<NudgeButton>(find.byType(NudgeButton)).nudged;

void main() {
  testFaceFits('group', (size) => GroupFaceExample(size: size));
  testFaceFits(
    'no group',
    (size) => GroupFaceView(
      size: size,
      data: const GroupFaceData(status: GroupFaceStatus.none),
    ),
  );

  testWidgets('shows the first group and only its week', (tester) async {
    final groups = FakeGroups();
    await _pump(tester, groups, size: HomeWidgetSize.small);
    expect(find.text('No group yet'), findsNothing);
    await _answer(tester, groups);
    expect(groups.watched, ['g1 last7Days']);
    expect(find.text('Group g1'), findsOneWidget);
    expect(find.text('1 h 30 min behind Aruzhan'), findsOneWidget);
    expect(groups.cooldownsWatched, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('no group and a failure are plain text', (tester) async {
    final groups = FakeGroups();
    var opened = 0;
    await _pump(tester, groups, onOpen: () => opened++);
    groups.memberships.add([]);
    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('No group yet'));
    await tester.pumpAndSettle();
    expect(opened, 1);

    groups.memberships.add([membership('g1')]);
    await tester.pump();
    groups.stats.addError(StateError('denied'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Could not load the group'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('listens only while the tile and the app are on screen', (
    tester,
  ) async {
    final groups = FakeGroups();
    await _pump(tester, groups);
    await _answer(tester, groups);
    expect(groups.isWatched, isTrue);

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    expect(groups.isWatched, isFalse);
    // the last known state stays
    expect(find.text('Aruzhan'), findsOneWidget);

    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    expect(groups.memberships.hasListener, isTrue);

    await tester.pumpWidget(const SizedBox());
    expect(groups.isWatched, isFalse);
  });

  testWidgets('a nudge is sent once and then waits for the cooldown', (
    tester,
  ) async {
    final groups = FakeGroups();
    await _pump(tester, groups);
    await _answer(tester, groups);
    expect(groups.cooldownsWatched, ['Zarina']);
    await tester.tap(find.byType(NudgeButton));
    await tester.pump();
    expect(_nudged(tester), isTrue);
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.byType(NudgeButton));
    await tester.pump();
    expect(groups.nudged, ['Zarina']);
    expect(find.textContaining('Please wait'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a cooldown from before is respected', (tester) async {
    final groups = FakeGroups();
    await _pump(tester, groups);
    await _answer(tester, groups);
    groups.cooldowns.add(DateTime.now().subtract(const Duration(minutes: 5)));
    await tester.pump();
    await tester.pump();
    expect(_nudged(tester), isTrue);

    groups.cooldowns.add(DateTime.now().subtract(const Duration(hours: 2)));
    await tester.pump();
    await tester.pump();
    expect(_nudged(tester), isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a failed nudge can be tried again', (tester) async {
    final groups = FakeGroups()..nudgeError = StateError('no');
    await _pump(tester, groups);
    await _answer(tester, groups);
    await tester.tap(find.byType(NudgeButton));
    await tester.pump();
    await tester.pump();
    expect(find.text('Could not send the nudge.'), findsOneWidget);
    expect(_nudged(tester), isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the finger rests with reduce motion on', (tester) async {
    final groups = FakeGroups();
    await _pump(tester, groups, reduceMotion: true);
    await _answer(tester, groups);
    await tester.pump(const Duration(seconds: 2));
    expect(tester.hasRunningAnimations, isFalse);
    await tester.tap(find.byType(NudgeButton));
    await tester.pump();
    expect(groups.nudged, ['Zarina']);
    await tester.pumpWidget(const SizedBox());
  });
}
