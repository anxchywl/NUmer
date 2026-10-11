import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';

class _Page extends StatefulWidget {
  const _Page();

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  bool _isOpen = false;

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_isOpen,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) setState(() => _isOpen = false);
    },
    child: NumerScrollPage(
      title: const Text('Page'),
      actions: [
        NumerIconAction(
          icon: const Icon(Icons.add_rounded),
          tooltip: 'Add',
          onPressed: () {},
        ),
      ],
      search: NumerSearch(
        isOpen: _isOpen,
        controller: _text,
        focus: _focus,
        tooltip: 'Search',
        hint: 'Name',
        onOpen: () => setState(() => _isOpen = true),
      ),
      slivers: [
        NumerSliverSwap(
          shown: _isOpen,
          sliver: SliverToBoxAdapter(child: Text(_isOpen ? 'found' : 'all')),
        ),
      ],
    ),
  );
}

Future<void> _pump(WidgetTester tester, {bool isStill = false}) =>
    tester.pumpWidget(
      MaterialApp(
        theme: NumerTheme.build(
          seed: const Color.fromARGB(255, 68, 138, 255),
          brightness: Brightness.light,
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: isStill),
          child: child!,
        ),
        home: const _Page(),
      ),
    );

final _icon = find.byIcon(Icons.search_rounded);

void main() {
  testWidgets('the field grows out of the icon and folds back', (tester) async {
    await _pump(tester);
    final closed = tester.getCenter(_icon);
    expect(find.byType(TextField), findsNothing);
    expect(closed.dx, lessThan(tester.getCenter(find.byTooltip('Add')).dx));

    await tester.tap(_icon);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    final halfway = tester.getCenter(_icon);
    await tester.pumpAndSettle();
    final open = tester.getCenter(_icon);
    expect(halfway.dx, inExclusiveRange(open.dx, closed.dx));
    expect(open.dy, closed.dy);
    expect(tester.testTextInput.isVisible, isTrue);
    expect(find.byType(TextField).hitTestable(), findsOneWidget);
    expect(find.byTooltip('Add').hitTestable(), findsNothing);
    expect(find.text('found'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(tester.getCenter(_icon), closed);
    expect(find.byType(TextField), findsNothing);
    expect(tester.testTextInput.isVisible, isFalse);
    expect(find.byTooltip('Add').hitTestable(), findsOneWidget);
    expect(find.text('all'), findsOneWidget);
  });

  testWidgets('a change taken back halfway ends where it began', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(_icon);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(find.text('all'), findsOneWidget);
  });

  testWidgets('reduce motion opens it at once', (tester) async {
    await _pump(tester, isStill: true);
    await tester.tap(_icon);
    await tester.pump();
    await tester.pump();
    expect(find.text('Name'), findsOneWidget);
    expect(find.text('found'), findsOneWidget);
  });
}
