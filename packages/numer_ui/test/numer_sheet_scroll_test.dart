import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';

Future<void> _open(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => showNumerSheet<void>(
            context,
            title: 'Title',
            builder: (_) => const SizedBox(height: 900, child: Text('Body')),
            primaryAction: FilledButton(
              onPressed: () {},
              child: const Text('Save'),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the title and the button move with the content', (tester) async {
    await _open(tester);
    final title = tester.getTopLeft(find.text('Title')).dy;
    final save = tester.getTopLeft(find.text('Save')).dy;

    await tester.drag(find.text('Title'), const Offset(0, -200));
    await tester.pump();

    expect(tester.getTopLeft(find.text('Title')).dy, lessThan(title - 100));
    expect(tester.getTopLeft(find.text('Save')).dy, lessThan(save - 100));
  });

  testWidgets('a long pull past the top closes, a short one does not', (
    tester,
  ) async {
    await _open(tester);
    await tester.drag(find.text('Title'), const Offset(0, 40));
    await tester.pumpAndSettle();
    expect(find.text('Title'), findsOneWidget);

    await tester.drag(find.text('Title'), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(find.text('Title'), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });
}
