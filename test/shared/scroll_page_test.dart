import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/shared/widgets/scroll_page.dart';

Widget _page({RefreshCallback? onRefresh, int rows = 40}) => MaterialApp(
  home: ScrollPage(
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
}
