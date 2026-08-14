import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';

const _seed = Color.fromARGB(255, 68, 138, 255);

Future<void> _open(
  WidgetTester tester,
  void Function(BuildContext) open, {
  double height = 844,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(390, height);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => open(context),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

double _height(WidgetTester tester) =>
    tester.getSize(find.byType(BottomSheet)).height;

const _tall = SizedBox(
  height: 3000,
  child: Align(alignment: Alignment.topCenter, child: Text('content')),
);

void _numerSheet(BuildContext context) => showNumerSheet<void>(
  context,
  title: 'Long',
  builder: (_) => _tall,
  primaryAction: FilledButton(onPressed: () {}, child: const Text('Save')),
);

void main() {
  for (final isPageColoured in [true, false]) {
    testWidgets('an open sheet follows the theme, page: $isPageColoured', (
      tester,
    ) async {
      final mode = ValueNotifier(ThemeMode.light);
      addTearDown(mode.dispose);
      await tester.pumpWidget(
        ValueListenableBuilder(
          valueListenable: mode,
          builder: (_, value, _) => MaterialApp(
            theme: NumerTheme.build(seed: _seed, brightness: Brightness.light),
            darkTheme: NumerTheme.build(
              seed: _seed,
              brightness: Brightness.dark,
            ),
            themeMode: value,
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => showNumerCappedSheet<void>(
                  context: context,
                  isPageColoured: isPageColoured,
                  builder: (_) => const Text('content'),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      mode.value = ThemeMode.dark;
      await tester.pumpAndSettle();

      final content = find.text('content');
      final scheme = Theme.of(tester.element(content)).colorScheme;
      final behind = tester.widget<Material>(
        find.ancestor(of: content, matching: find.byType(Material)).first,
      );
      expect(scheme.brightness, Brightness.dark);
      expect(
        behind.color,
        isPageColoured ? scheme.surface : scheme.surfaceContainerLow,
      );
    });
  }

  testWidgets('a long sheet stops at 80% and scrolls inside', (tester) async {
    await _open(tester, _numerSheet);
    expect(_height(tester), closeTo(844 * 0.8, 0.01));

    final before = tester.getTopLeft(find.text('content')).dy;
    await tester.drag(find.text('content'), const Offset(0, -100));
    await tester.pump();
    expect(tester.getTopLeft(find.text('content')).dy, lessThan(before));
    expect(find.text('Save').hitTestable(), findsNothing);

    await tester.ensureVisible(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Save').hitTestable(), findsOneWidget);
    expect(find.text('Long').hitTestable(), findsNothing);
  });

  testWidgets('a short sheet keeps its own height', (tester) async {
    await _open(
      tester,
      (context) => showNumerCappedSheet<void>(
        context: context,
        scrolls: true,
        builder: (_) => const SizedBox(height: 120),
      ),
    );
    expect(_height(tester), 120);
  });

  testWidgets('a plain column scrolls under the cap', (tester) async {
    await _open(
      tester,
      (context) => showNumerCappedSheet<void>(
        context: context,
        scrolls: true,
        builder: (_) =>
            const Column(mainAxisSize: MainAxisSize.min, children: [_tall]),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(_height(tester), closeTo(844 * 0.8, 0.01));
  });

  testWidgets('the keyboard counts towards the 80%', (tester) async {
    await _open(tester, _numerSheet);
    tester.view.viewInsets = const FakeViewPadding(bottom: 336);
    await tester.pumpAndSettle();
    expect(_height(tester), closeTo(844 * 0.8, 0.01));
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byType(FilledButton)).bottom,
      lessThanOrEqualTo(844 - 336),
    );
  });

  testWidgets('a short screen leaves room above the keyboard', (tester) async {
    await _open(tester, _numerSheet, height: 568);
    expect(_height(tester), closeTo(568 * 0.8, 0.01));

    tester.view.viewInsets = const FakeViewPadding(bottom: 253);
    await tester.pumpAndSettle();
    expect(_height(tester), 253 + 280);
  });
}
