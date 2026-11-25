import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';

const _seed = Color.fromARGB(255, 68, 138, 255);

const _shape = NumerSkeletonShape(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [NumerSkeletonBox.circle(48), NumerSkeletonBox(height: 20)],
  ),
);

Widget _app(Widget child, {bool isStill = false, double textScale = 1}) =>
    MaterialApp(
      theme: NumerTheme.build(seed: _seed, brightness: Brightness.dark),
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: isStill,
          textScaler: TextScaler.linear(textScale),
        ),
        child: page!,
      ),
      home: Scaffold(
        body: Align(alignment: Alignment.topCenter, child: child),
      ),
    );

double _opacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find.descendant(
        of: find.byType(NumerSkeletonShape).last,
        matching: find.byType(FadeTransition),
      ),
    )
    .opacity
    .value;

void main() {
  testWidgets('keeps its room from the start and is seen after 300 ms', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_shape));
    final size = tester.getSize(find.byType(NumerSkeletonShape));
    expect(size.height, 68);
    await tester.pump(const Duration(milliseconds: 299));
    expect(_opacity(tester), 0);

    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
    expect(_opacity(tester), 1);
    expect(tester.getSize(find.byType(NumerSkeletonShape)), size);
    // it stands still once it is there
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.byType(NumerPending), findsOneWidget);
  });

  testWidgets('reduced motion shows it without a fade', (tester) async {
    await tester.pumpWidget(_app(_shape, isStill: true));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(_opacity(tester), 1);
  });

  testWidgets('the next step of a wait goes on at once', (tester) async {
    await tester.pumpWidget(_app(_shape));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_app(const SizedBox(child: _shape)));
    expect(_opacity(tester), 1);

    // a wait that starts on its own is quiet again
    await tester.pumpWidget(_app(const SizedBox()));
    await tester.pumpWidget(_app(_shape));
    expect(_opacity(tester), 0);
    await tester.pumpWidget(_app(const SizedBox()));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a line is as high as its text at any size', (tester) async {
    for (final scale in [1.0, 1.6]) {
      late TextStyle style;
      await tester.pumpWidget(
        _app(
          textScale: scale,
          Builder(
            builder: (context) {
              style = context.text.heading;
              return Column(
                children: [
                  Text('Robotics night', style: style),
                  NumerSkeletonLine(style, share: 0.5),
                ],
              );
            },
          ),
        ),
      );
      final line = find.byType(NumerSkeletonLine);
      expect(
        tester.getSize(line).height,
        tester.getSize(find.text('Robotics night')).height,
      );
      final box = tester.getSize(find.byType(NumerSkeletonBox));
      expect(tester.getSize(line).width, 800);
      expect(box.width, 400);
    }
  });

  testWidgets('boxes take the quiet colour of the design', (tester) async {
    await tester.pumpWidget(_app(const NumerSkeletonBox(height: 20)));
    final box = find.descendant(
      of: find.byType(NumerSkeletonBox),
      matching: find.byType(DecoratedBox),
    );
    final decoration =
        tester.widget<DecoratedBox>(box).decoration as BoxDecoration;
    final scheme = Theme.of(tester.element(box)).colorScheme;
    expect(decoration.color, scheme.onSurface.withValues(alpha: 0.08));
    expect(decoration.borderRadius, BorderRadius.circular(NumerRadius.sm));
  });

  testWidgets('a field is as high as the real one', (tester) async {
    final controller = TextEditingController(text: 'Calc');
    addTearDown(controller.dispose);
    for (final lines in [1, 2]) {
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              NumerFormField(
                controller: controller,
                hint: 'Name',
                formatters: const [],
                maxLength: 32,
                maxLines: lines,
              ),
              NumerSkeletonField(lines: lines),
            ],
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(NumerSkeletonField)),
        tester.getSize(find.byType(NumerFormField)),
      );
    }
  });

  testWidgets('a line keeps its width in a stretched column', (tester) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [NumerSkeletonLine(context.text.label, width: 40)],
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(NumerSkeletonBox)).width, 40);
  });
}
