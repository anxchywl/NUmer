import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/home/faces/group/group_face.dart';
import 'package:numer_app/features/home/faces/group/group_face_data.dart';
import 'package:numer_app/features/home/faces/group/group_face_view.dart';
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
    ChangeNotifierProvider<AppState>(create: (_) => FakeState()),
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

  testWidgets('below a full list the time stands in for the place', (
    tester,
  ) async {
    final data = GroupFaceData.of(
      name: 'Calc',
      stats: statistics([for (var i = 0; i < 100; i++) member('m$i', 200)]),
      uid: 'me',
      now: DateTime(2026, 12, 4),
      ownSeconds: 80 * 60,
    );
    for (final size in HomeWidgetSize.values) {
      await pumpFace(tester, GroupFaceView(size: size, data: data));
      expect(find.textContaining('101'), findsNothing);
    }
    await pumpFace(
      tester,
      GroupFaceView(size: HomeWidgetSize.small, data: data),
    );
    expect(find.text('1 h 20 min'), findsOneWidget);
    expect(find.text('2 h behind m0'), findsOneWidget);
  });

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

  for (final size in [HomeWidgetSize.medium, HomeWidgetSize.large]) {
    testWidgets('a member opens the group at ${size.name}', (tester) async {
      final groups = FakeGroups();
      var opened = 0;
      await _pump(tester, groups, size: size, onOpen: () => opened++);
      await _answer(tester, groups);
      final isLarge = size == HomeWidgetSize.large;
      // the row shows only initials
      await tester.tap(find.text(isLarge ? 'Daniyar' : 'D'));
      expect(opened, 1);
      if (isLarge) {
        await tester.tap(find.text('Zarina'));
        expect(opened, 2);
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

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

  testWidgets('midnight asks for the statistics of the new day', (
    tester,
  ) async {
    final groups = FakeGroups();
    final start = tester.binding.clock.now();
    await pumpFace(
      tester,
      GroupFace(
        size: HomeWidgetSize.small,
        onOpen: () {},
        clock: () => DateTime(
          2026,
          11,
          29,
          23,
          50,
        ).add(tester.binding.clock.now().difference(start)),
      ),
      providers: [
        ChangeNotifierProvider<AppState>(create: (_) => FakeState()),
        Provider<GroupService>.value(value: groups),
        ChangeNotifierProvider<AuthController>(create: (_) => FakeAuth()),
      ],
    );
    await _answer(tester, groups);
    await tester.pump(const Duration(minutes: 11));
    await _answer(tester, groups);
    expect(groups.watched, hasLength(2));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the finger sleeps while nobody can see it', (tester) async {
    final pages = PageController();
    addTearDown(pages.dispose);
    final hidden = ValueNotifier(false);
    addTearDown(hidden.dispose);
    await pumpFace(
      tester,
      PageView(
        controller: pages,
        children: [
          ValueListenableBuilder(
            valueListenable: hidden,
            builder: (_, isHidden, child) =>
                TickerMode(enabled: !isHidden, child: child!),
            child: KeepAlivePage(
              child: Center(
                child: NudgeButton(name: 'Z', nudged: false, onTap: () {}),
              ),
            ),
          ),
          const SizedBox(),
        ],
      ),
    );
    Future<bool> pokes({int frames = 30}) async {
      for (var i = 0; i < frames; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        final painter =
            tester
                    .widget<CustomPaint>(
                      find.descendant(
                        of: find.byType(NudgeButton, skipOffstage: false),
                        matching: find.byType(CustomPaint, skipOffstage: false),
                        skipOffstage: false,
                      ),
                    )
                    .painter!
                as NudgePainter;
        if (painter.poke > 0.01) return true;
      }
      return false;
    }

    expect(await pokes(), isTrue);
    pages.jumpToPage(1);
    await tester.pump(const Duration(seconds: 1));
    expect(await pokes(), isFalse);
    pages.jumpToPage(0);
    await tester.pump();
    expect(await pokes(), isTrue);

    // a poke that was started unseen would show at once
    Future<void> restsAfter(VoidCallback hide, VoidCallback show) async {
      await tester.pump(const Duration(milliseconds: 600));
      hide();
      await tester.pump();
      await tester.pump(const Duration(seconds: 10));
      show();
      await tester.pump();
      expect(await pokes(frames: 8), isFalse);
      expect(await pokes(), isTrue);
    }

    await restsAfter(() => hidden.value = true, () => hidden.value = false);
    final binding = tester.binding;
    await restsAfter(
      () => [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
      ].forEach(binding.handleAppLifecycleStateChanged),
      () => [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ].forEach(binding.handleAppLifecycleStateChanged),
    );
    await tester.pumpWidget(const SizedBox());
  });
}

class KeepAlivePage extends StatefulWidget {
  const KeepAlivePage({super.key, required this.child});

  final Widget child;

  @override
  State<KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<KeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
