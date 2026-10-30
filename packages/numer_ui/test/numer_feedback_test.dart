import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';

void main() {
  late List<NumerTouch> played;

  setUp(() {
    played = [];
    NumerFeedback.player = played.add;
  });
  tearDown(() => NumerFeedback.player = NumerFeedback.vibrate);

  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: NumerTheme.build(
        seed: ThemeData().primaryColor,
        brightness: Brightness.light,
      ),
      home: Scaffold(body: Center(child: child)),
    ),
  );

  testWidgets('every kind of button plays one tap', (tester) async {
    await pump(
      tester,
      Column(
        children: [
          NumerPressable(onTap: () {}, child: const Text('own')),
          FilledButton(onPressed: () {}, child: const Text('filled')),
          TextButton(onPressed: () {}, child: const Text('text')),
          IconButton(onPressed: () {}, icon: const Text('icon')),
          const FilledButton(onPressed: null, child: Text('disabled')),
        ],
      ),
    );
    for (final label in ['own', 'filled', 'text', 'icon']) {
      played.clear();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(played, [NumerTouch.tap], reason: label);
    }
    played.clear();
    await tester.tap(find.text('disabled'));
    await tester.pumpAndSettle();
    expect(played, isEmpty);
  });

  testWidgets('what a press leads to replaces its tap', (tester) async {
    await pump(
      tester,
      NumerPressable(
        onTap: () => NumerFeedback.play(NumerTouch.done),
        child: const Text('check'),
      ),
    );
    await tester.tap(find.text('check'));
    await tester.pumpAndSettle();
    expect(played, [NumerTouch.done]);
  });

  testWidgets('a scroll that starts on a button plays nothing', (tester) async {
    await pump(
      tester,
      ListView(
        children: [
          FilledButton(onPressed: () {}, child: const Text('first')),
          const SizedBox(height: 2000),
        ],
      ),
    );
    await tester.drag(find.text('first'), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(played, isEmpty);
  });
}
