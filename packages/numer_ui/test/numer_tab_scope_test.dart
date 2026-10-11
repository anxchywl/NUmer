import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';

Widget _page({required bool isTab, NumerSearch? search}) {
  final page = NumerScrollPage(
    title: const Text('Events'),
    search: search,
    slivers: const [SliverToBoxAdapter(child: Text('body'))],
  );
  return isTab
      ? NumerTabScope(trailing: const Text('avatar'), child: page)
      : page;
}

Future<void> _push(WidgetTester tester, Widget page) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: NumerTheme.build(
        seed: const Color.fromARGB(255, 68, 138, 255),
        brightness: Brightness.light,
      ),
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => page)),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a pushed page has a way back and no avatar', (tester) async {
    await _push(tester, _page(isTab: false));
    expect(find.byType(BackButtonIcon), findsOneWidget);
    expect(find.text('avatar'), findsNothing);
  });

  testWidgets('a tab has the avatar and no way back', (tester) async {
    await _push(tester, _page(isTab: true));
    expect(find.byType(BackButtonIcon), findsNothing);
    expect(find.text('avatar'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Events')).dx, 18);
  });

  testWidgets('an open search of a tab gets its arrow', (tester) async {
    final text = TextEditingController();
    final focus = FocusNode();
    addTearDown(text.dispose);
    addTearDown(focus.dispose);
    await _push(
      tester,
      _page(
        isTab: true,
        search: NumerSearch(
          isOpen: true,
          controller: text,
          focus: focus,
          tooltip: 'Search',
          hint: 'Name',
          onOpen: () {},
        ),
      ),
    );
    expect(find.byTooltip('Back'), findsOneWidget);
  });
}
