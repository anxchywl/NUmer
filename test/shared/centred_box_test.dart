import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/shared/widgets/centred_box.dart';

void main() {
  testWidgets('a tall box takes 80% of the screen and keeps its sides', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 600);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showCentredBox<void>(
              context,
              builder: (_) => const SizedBox(width: 320, height: 2000),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final box = tester.getSize(find.byType(SingleChildScrollView));
    expect(box, const Size(288, 480));
  });
}
