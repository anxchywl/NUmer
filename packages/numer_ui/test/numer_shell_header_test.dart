import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';

const _avatar = ColoredBox(key: Key('avatar'), color: Colors.transparent);

void main() {
  testWidgets('keeps a 48 target for the avatar at the right', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: NumerTheme.build(
          seed: const Color.fromARGB(255, 68, 138, 255),
          brightness: Brightness.light,
        ),
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              NumerShellHeader(
                title: const Text('Study'),
                actions: [
                  IconButton(
                    tooltip: 'Add',
                    onPressed: () {},
                    icon: const Icon(Icons.add),
                  ),
                ],
                avatar: _avatar,
                avatarTooltip: 'Settings',
                onAvatarPressed: () => taps++,
              ),
            ],
          ),
        ),
      ),
    );
    final button = find.ancestor(
      of: find.byKey(const Key('avatar')),
      matching: find.byType(NumerIconAction),
    );
    final size = tester.getSize(button);

    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
    expect(
      tester.getSize(find.byKey(const Key('avatar'))),
      const Size.square(32),
    );
    expect(tester.widget<NumerIconAction>(button).tooltip, 'Settings');
    expect(
      tester.getRect(button).left,
      greaterThanOrEqualTo(tester.getRect(find.byTooltip('Add')).right),
    );

    await tester.tap(button);
    expect(taps, 1);
  });

  testWidgets('three actions are refused', (tester) async {
    final header = NumerShellHeader(
      title: const Text('Study'),
      actions: const [SizedBox(), SizedBox(), SizedBox()],
      avatar: _avatar,
      avatarTooltip: 'Settings',
      onAvatarPressed: () {},
    );

    await tester.pumpWidget(
      Builder(
        builder: (context) {
          expect(() => header.build(context), throwsAssertionError);
          return const SizedBox();
        },
      ),
    );
  });

  for (final (safeTop, height, held) in [
    (47.0, 104.0, 92.0),
    (59.0, 116.0, 104.0),
    (24.0, 92.0, 80.0),
    (0.0, 68.0, 56.0),
  ]) {
    testWidgets('leaves with the page under $safeTop', (tester) async {
      await _pumpPage(tester, safeTop: safeTop);
      expect(_header(tester).height, height);
      expect(_lineAlpha(tester), 0);
      final title = tester.getRect(find.text('Study'));
      expect(title.left, 18);
      expect(title.height, 30);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(find.text('Study').hitTestable(), findsNothing);
      expect(find.byTooltip('Settings').hitTestable(), findsNothing);

      await _pumpPage(tester, safeTop: safeTop, editing: const Text('Done'));
      await tester.pumpAndSettle();
      expect(_header(tester).top, 0);
      expect(_header(tester).height, held);
      expect(_lineAlpha(tester), 1);
      expect(tester.getRect(find.text('Study')), title);
      expect(find.text('Done').hitTestable(), findsOneWidget);
    });
  }

  testWidgets('a long title at a large size fits a narrow screen', (
    tester,
  ) async {
    await _pumpPage(
      tester,
      width: 320,
      scale: 2,
      title: 'Сіздің тобыңыз',
      actions: 2,
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(find.text('Сіздің тобыңыз')).right,
      lessThanOrEqualTo(tester.getRect(find.byTooltip('0')).left),
    );
  });
}

Rect _header(WidgetTester tester) => tester.getRect(
  find
      .descendant(
        of: find.byType(NumerShellHeader),
        matching: find.byType(Material),
      )
      .first,
);

double _lineAlpha(WidgetTester tester) => tester
    .widgetList<ColoredBox>(
      find.descendant(
        of: find.byType(NumerShellHeader),
        matching: find.byType(ColoredBox),
      ),
    )
    .last
    .color
    .a;

Future<void> _pumpPage(
  WidgetTester tester, {
  double safeTop = 47,
  double width = 390,
  double scale = 1,
  String title = 'Study',
  int actions = 0,
  Widget? editing,
}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 844);
  tester.view.padding = FakeViewPadding(top: safeTop);
  tester.view.viewPadding = FakeViewPadding(top: safeTop);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: CustomScrollView(
          slivers: [
            NumerShellHeader(
              title: Text(title),
              actions: [
                for (var i = 0; i < actions; i++)
                  NumerIconAction(
                    icon: const Icon(Icons.add),
                    tooltip: '$i',
                    onPressed: () {},
                  ),
              ],
              avatar: const SizedBox(),
              avatarTooltip: 'Settings',
              onAvatarPressed: () {},
              editing: editing,
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 2000)),
          ],
        ),
      ),
    ),
  );
}
