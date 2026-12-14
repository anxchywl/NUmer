import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';

const _seed = Color.fromARGB(255, 68, 138, 255);

TextStyle _styleOf(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style!;

Future<void> _push(
  WidgetTester tester,
  Brightness brightness,
  Widget screen,
) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: NumerTheme.build(seed: _seed, brightness: brightness),
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => screen)),
          child: const Text('Open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

void main() {
  final screens = <String, Widget>{
    'a module': const NumerModuleScaffold(title: 'Title', body: SizedBox()),
    'a plain screen': Scaffold(appBar: AppBar(title: const Text('Title'))),
    'a sliver screen': const Scaffold(
      body: CustomScrollView(slivers: [SliverAppBar(title: Text('Title'))]),
    ),
  };

  for (final brightness in Brightness.values) {
    for (final MapEntry(:key, :value) in screens.entries) {
      testWidgets('$key titles in screenTitle, ${brightness.name}', (
        tester,
      ) async {
        await _push(tester, brightness, value);

        final style = _styleOf(tester, 'Title');
        final expected = tester.element(find.text('Title')).text.screenTitle;
        expect(style.fontSize, 22);
        expect(style.fontSize, expected.fontSize);
        expect(style.height, expected.height);
        expect(style.fontWeight, FontWeight.w700);
        expect(style.color, expected.color);
        expect(
          tester.getCenter(find.text('Title')).dy,
          tester.getCenter(find.byType(BackButton)).dy,
        );
      });
    }
  }
}
