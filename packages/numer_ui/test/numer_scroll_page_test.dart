import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';

Widget _page({RefreshCallback? onRefresh, int rows = 40}) => MaterialApp(
  home: NumerScrollPage(
    title: const Text('Page'),
    onRefresh: onRefresh,
    slivers: [
      SliverList.list(
        children: [
          for (var row = 0; row < rows; row++)
            SizedBox(height: 50, child: Text('row $row')),
        ],
      ),
    ],
  ),
);

void main() {
  testWidgets('the header leaves with the page and comes back at its top', (
    tester,
  ) async {
    await tester.pumpWidget(_page());
    await tester.drag(find.text('row 5'), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(find.text('Page').hitTestable(), findsNothing);

    await tester.drag(find.text('row 8'), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.text('Page').hitTestable(), findsOneWidget);
  });

  testWidgets('a short page can still be pulled to refresh', (tester) async {
    var refreshes = 0;
    await tester.pumpWidget(_page(rows: 1, onRefresh: () async => refreshes++));
    await tester.fling(find.text('row 0'), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();
    expect(refreshes, 1);
  });

  testWidgets('what reaches out of the page may be drawn above the header', (
    tester,
  ) async {
    for (final isOver in [false, true]) {
      await tester.pumpWidget(
        RepaintBoundary(
          child: MaterialApp(
            home: NumerScrollPage(
              title: const Text('Page'),
              isOverHeader: isOver,
              slivers: const [SliverToBoxAdapter(child: _Reaching())],
            ),
          ),
        ),
      );
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byType(RepaintBoundary).first,
      );
      final pixel = await tester.runAsync(() async {
        final image = await boundary.toImage();
        final bytes = await image.toByteData();
        final at = 4 * (image.width * (kToolbarHeight ~/ 2) + image.width ~/ 2);
        image.dispose();
        return bytes!.getUint32(at);
      });
      final ink = Theme.of(
        tester.element(find.byType(_Reaching)),
      ).colorScheme.error.toARGB32();
      expect(pixel == ((ink << 8) & 0xFFFFFFFF | 0xFF), isOver);
    }
  });
}

class _Reaching extends StatelessWidget {
  const _Reaching();

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: const Offset(0, -kToolbarHeight),
    child: ColoredBox(
      color: Theme.of(context).colorScheme.error,
      child: const SizedBox(height: kToolbarHeight),
    ),
  );
}
