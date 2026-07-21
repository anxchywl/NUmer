import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/shared/widgets/mode_switch.dart';
import 'package:numer_ui/numer_ui.dart';

const _labels = ['Week', 'Month', 'Year'];

void main() {
  testWidgets('the thumb lies under the chosen label', (tester) async {
    for (final (index, label) in _labels.indexed) {
      await tester.pumpWidget(
        MaterialApp(
          theme: NumerTheme.build(
            seed: Colors.indigo,
            brightness: Brightness.light,
          ),
          home: Scaffold(
            body: ModeSwitch(
              labels: _labels,
              selected: index,
              onSelect: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final track = find.descendant(
        of: find.byType(ModeSwitch),
        matching: find.byWidgetPredicate(
          (widget) => widget is Container && widget.decoration != null,
        ),
      );
      expect(
        tester.getSize(track),
        Size(tester.getSize(find.byType(ModeSwitch)).width, 44),
      );
      final thumb = tester.getRect(
        find.descendant(
          of: find.byType(FractionallySizedBox),
          matching: find.byType(DecoratedBox),
        ),
      );
      final text = tester.getCenter(find.text(label));
      expect(thumb.height, 36);
      expect(thumb.center.dy, closeTo(text.dy, 1));
      expect(thumb.center.dx, closeTo(text.dx, 4));
    }
  });
}
