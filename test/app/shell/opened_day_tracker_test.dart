import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/shell/opened_day_tracker.dart';
import 'package:numer_app/core/data/calendar_days.dart';

void main() {
  late DateTime now;
  late bool ready;
  late List<int> recorded;
  late List<bool> openings;
  late DateTime? shown;

  setUp(() {
    now = DateTime(2026, 12, 27, 23, 59);
    ready = true;
    recorded = [];
    openings = [];
    shown = null;
  });

  void lifecycle(WidgetTester tester, AppLifecycleState state) =>
      tester.binding.handleAppLifecycleStateChanged(state);

  Future<void> mount(WidgetTester tester) async {
    await tester.pumpWidget(
      OpenedDayTracker(
        clock: () => now,
        isReady: () => ready,
        record: (day) async {
          recorded.add(day.dayNumber);
          return true;
        },
        onOpened: openings.add,
        builder: (_, day) {
          shown = day;
          return const SizedBox();
        },
      ),
    );
    await tester.pump();
  }

  testWidgets('a ready foreground launch counts, midnight counts again', (
    tester,
  ) async {
    lifecycle(tester, AppLifecycleState.resumed);
    await mount(tester);
    expect(recorded, [20261227]);
    expect(shown?.dayNumber, 20261227);

    now = DateTime(2026, 12, 28);
    await tester.pump(const Duration(minutes: 1));
    await tester.pump();
    expect(recorded, [20261227, 20261228]);
    expect(shown?.dayNumber, 20261228);
    expect(openings, [true, true]);

    lifecycle(tester, AppLifecycleState.inactive);
    lifecycle(tester, AppLifecycleState.resumed);
    await tester.pump();
    expect(recorded, [20261227, 20261228]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('background launch and midnight wait until the next resume', (
    tester,
  ) async {
    lifecycle(tester, AppLifecycleState.paused);
    await mount(tester);
    expect(recorded, isEmpty);
    lifecycle(tester, AppLifecycleState.hidden);
    lifecycle(tester, AppLifecycleState.inactive);
    lifecycle(tester, AppLifecycleState.resumed);
    await tester.pump();
    expect(recorded, [20261227]);

    lifecycle(tester, AppLifecycleState.inactive);
    lifecycle(tester, AppLifecycleState.hidden);
    lifecycle(tester, AppLifecycleState.paused);
    now = DateTime(2026, 12, 28, 8);
    await tester.pump(const Duration(hours: 8));
    expect(recorded, [20261227]);
    lifecycle(tester, AppLifecycleState.hidden);
    lifecycle(tester, AppLifecycleState.inactive);
    lifecycle(tester, AppLifecycleState.resumed);
    await tester.pump();
    expect(recorded, [20261227, 20261228]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an unready account cannot record a day', (tester) async {
    ready = false;
    lifecycle(tester, AppLifecycleState.resumed);
    await mount(tester);
    expect(recorded, isEmpty);
    ready = true;
    lifecycle(tester, AppLifecycleState.inactive);
    lifecycle(tester, AppLifecycleState.resumed);
    await tester.pump();
    expect(recorded, [20261227]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a date correction is noticed while the app stays open', (
    tester,
  ) async {
    now = DateTime(2026, 12, 27, 9);
    lifecycle(tester, AppLifecycleState.resumed);
    await mount(tester);
    now = DateTime(2026, 12, 30, 9);
    await tester.pump(const Duration(minutes: 1));
    now = DateTime(2026, 12, 28, 9);
    await tester.pump(const Duration(minutes: 1));
    expect(recorded, [20261227, 20261230, 20261228]);
    await tester.pumpWidget(const SizedBox());
  });
}
