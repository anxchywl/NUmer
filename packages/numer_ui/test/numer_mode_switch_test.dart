import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';

const _labels = ['Week', 'Month', 'Year'];

void main() {
  testWidgets('the line lies under the chosen label', (tester) async {
    for (final (index, label) in _labels.indexed) {
      await tester.pumpWidget(
        MaterialApp(
          theme: NumerTheme.build(
            seed: NumerColors.light.gold,
            brightness: Brightness.light,
          ),
          home: Scaffold(
            body: NumerModeSwitch(
              labels: _labels,
              selected: index,
              onSelect: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final mark = tester.getRect(find.byType(NumerChoiceMark));
      final text = tester.getRect(find.text(label));
      expect(tester.getSize(find.byType(NumerModeSwitch)).height, 48);
      expect(mark.size, const Size(24, 3));
      expect(mark.center.dx, closeTo(text.center.dx, 1));
      expect(mark.top, greaterThan(text.bottom));
    }
  });

  testWidgets('the gaps between the words are the same', (tester) async {
    const labels = ['Done or not', 'Amount', 'Time'];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NumerModeSwitch(labels: labels, selected: 0, onSelect: (_) {}),
        ),
      ),
    );

    final [first, second, third] = [
      for (final label in labels) tester.getRect(find.text(label)),
    ];
    expect(second.left - first.right, closeTo(third.left - second.right, 1));
    expect(first.left, closeTo(800 - third.right, 1));
  });
}
