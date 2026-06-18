import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';

const _labels = ['Главная', 'Привычки', 'Учёба', 'Группы', 'Кампус'];

Future<void> _pump(
  WidgetTester tester, {
  double inset = 34,
  double width = 390,
  double scale = 1,
  int index = 0,
  bool reduceMotion = false,
  Brightness brightness = Brightness.light,
  ValueChanged<int>? onTap,
}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 844);
  tester.view.viewPadding = FakeViewPadding(bottom: inset);
  tester.view.padding = FakeViewPadding(bottom: inset);
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    MaterialApp(
      theme: NumerTheme.build(
        seed: const Color.fromARGB(255, 68, 138, 255),
        brightness: brightness,
      ),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: reduceMotion,
        ),
        child: child!,
      ),
      home: Align(
        alignment: Alignment.bottomCenter,
        child: NumerTabBar(
          currentIndex: index,
          onTap: onTap ?? (_) {},
          items: [
            for (final label in _labels)
              NumerTabItem(
                label: label,
                icon: Icons.home_outlined,
                selectedIcon: Icons.home,
              ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  for (final (name, inset, bottom) in [
    ('no inset', 0.0, 16.0),
    ('android gestures', 24.0, 24.0),
    ('home indicator', 34.0, 24.0),
    ('three buttons', 48.0, 56.0),
  ]) {
    testWidgets('floats above the system area: $name', (tester) async {
      await _pump(tester, inset: inset);
      final bar = tester.getRect(find.byType(ClipRRect));

      expect(bar.bottom, 844 - bottom);
      expect(bar.height, 64);
      expect(bar.left, 16);
      expect(bar.right, 390 - 16);
      final context = tester.element(find.byType(NumerTabBar));
      expect(NumerTabBar.topOf(context), bottom + 64);
    });
  }

  testWidgets('a slot is a full target and reports its index', (tester) async {
    final taps = <int>[];
    await _pump(tester, width: 320, onTap: taps.add);

    for (final slot in find.byType(NumerPressable).evaluate()) {
      expect(slot.size!.width, greaterThanOrEqualTo(48));
      expect(slot.size!.height, greaterThanOrEqualTo(48));
    }
    await tester.tap(find.text('Группы'));
    expect(taps, [3]);
  });

  testWidgets('only the current tab is announced as selected', (tester) async {
    await _pump(tester, index: 1);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Привычки')),
      containsSemantics(isSelected: true, isButton: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Главная')),
      containsSemantics(isSelected: false, isButton: true),
    );
  });

  for (final brightness in Brightness.values) {
    testWidgets('large text fits 320, ${brightness.name}', (tester) async {
      await _pump(tester, width: 320, scale: 2, brightness: brightness);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the selection fades over', (tester) async {
    await _pump(tester);
    await _pump(tester, index: 1);
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.byIcon(Icons.home), findsNWidgets(2));

    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.home), findsOneWidget);
  });

  testWidgets('reduce motion switches at once', (tester) async {
    await _pump(tester, reduceMotion: true);
    await _pump(tester, index: 1, reduceMotion: true);
    await tester.pump();
    expect(find.byIcon(Icons.home), findsOneWidget);
  });
}
