import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'groups_harness.dart';

class _FakeGroups implements GroupService {
  final watched = <StatisticsPeriod>[];

  @override
  Stream<GroupStatistics> watchGroupStatistics(
    String groupId,
    StatisticsPeriod period,
  ) {
    watched.add(period);
    return Stream.value(
      GroupStatistics(
        groupId: groupId,
        members: const [],
        periodStart: DateTime(2026),
        periodEnd: DateTime(2026),
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('choosing a period segment loads that period', (tester) async {
    final haptics = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments);
        }
        return null;
      },
    );
    final groups = _FakeGroups();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<GroupService>.value(value: groups),
          ChangeNotifierProvider<AppState>(create: (_) => FakeState()),
        ],
        child: MaterialApp(
          theme: NumerTheme.build(
            seed: Colors.indigo,
            brightness: Brightness.light,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const Scaffold(
            body: GroupLeaderboard(
              groupId: 'g1',
              currentUserId: 'u1',
              memberCount: 6,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NumerModeSwitch), findsOneWidget);

    await tester.tap(find.text('Week'));
    await tester.pumpAndSettle();

    expect(groups.watched, [
      StatisticsPeriod.today,
      StatisticsPeriod.last7Days,
    ]);
    expect(haptics, ['HapticFeedbackType.selectionClick']);
  });

  testWidgets('another period keeps the board until its times are read', (
    tester,
  ) async {
    final groups = _SlowWeek();
    rankAll(groups, board());
    await pumpGroups(tester, groups);
    expect(find.text('Aruzhan'), findsOneWidget);

    await tester.tap(find.text('Week'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(NumerSkeletonShape), findsNothing);
    expect(find.text('Aruzhan'), findsOneWidget);

    groups.week.add(
      GroupStatistics(
        groupId: 'g1',
        members: [
          student('me', 90),
          student('zar', 30, name: 'Zarina'),
        ],
        periodStart: DateTime(2026),
        periodEnd: DateTime(2026),
      ),
    );
    await settle(tester);
    expect(find.text('Aruzhan'), findsNothing);
    expect(find.text('1 h 30 min'), findsOneWidget);
  });
}

class _SlowWeek extends FakeGroups {
  final week = StreamController<GroupStatistics>();

  @override
  Stream<GroupStatistics> watchGroupStatistics(
    String groupId,
    StatisticsPeriod period,
  ) => period == StatisticsPeriod.last7Days
      ? week.stream
      : super.watchGroupStatistics(groupId, period);
}
