import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/shared/launch/entrance.dart';
import 'package:numer_app/shared/launch/entrance_reveal.dart';

void main() {
  late EntranceController entrance;
  setUp(
    () => entrance = EntranceController(const Entrance(EntrancePhase.waiting)),
  );
  tearDown(() => entrance.dispose());

  Future<void> pump(WidgetTester tester, {bool scoped = true}) {
    const pieces = Column(
      children: [
        EntranceReveal.header(child: Text('header')),
        EntranceReveal.tile(
          order: 0,
          outlineRadius: 24,
          child: SizedBox.square(dimension: 100, child: Text('first')),
        ),
        EntranceReveal.tile(order: 3, child: Text('fourth')),
        EntranceReveal.bar(child: Text('bar')),
      ],
    );
    return tester.pumpWidget(
      MaterialApp(
        home: scoped
            ? EntranceScope(controller: entrance, child: pieces)
            : pieces,
      ),
    );
  }

  double shown(WidgetTester tester, String text) => tester
      .widget<FadeTransition>(
        find
            .ancestor(
              of: find.text(text),
              matching: find.byType(FadeTransition),
            )
            .first,
      )
      .opacity
      .value;

  testWidgets('an outline leaves out the margin of its piece', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: EntranceScope(
          controller: entrance,
          child: const Align(
            alignment: Alignment.topLeft,
            child: EntranceReveal.bar(
              outlineRadius: 8,
              outlineMargin: EdgeInsets.fromLTRB(10, 0, 20, 30),
              child: SizedBox.square(dimension: 100),
            ),
          ),
        ),
      ),
    );
    expect(
      entrance.outlines().single.outerRect,
      const Rect.fromLTRB(10, 0, 80, 70),
    );
  });

  testWidgets('without a launch above, everything is there', (tester) async {
    await pump(tester, scoped: false);
    expect(shown(tester, 'header'), 1);
    expect(shown(tester, 'fourth'), 1);
  });

  testWidgets('pieces wait, then come in one after another', (tester) async {
    await pump(tester);
    for (final text in ['header', 'first', 'fourth', 'bar']) {
      expect(shown(tester, text), 0, reason: text);
    }

    entrance.value = const Entrance(EntrancePhase.playing);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));
    expect(shown(tester, 'first'), greaterThan(0));
    expect(shown(tester, 'fourth'), 0);

    // the end of the picture does not cut a piece short
    entrance.value = const Entrance(EntrancePhase.done);
    await tester.pump();
    expect(shown(tester, 'fourth'), lessThan(1));
    await tester.pump(const Duration(milliseconds: 400));
    expect(shown(tester, 'fourth'), 1);
  });

  testWidgets('the first run is slower and brings the bar last', (
    tester,
  ) async {
    await pump(tester);
    entrance.value = const Entrance(EntrancePhase.playing, firstRun: true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 380));
    expect(shown(tester, 'first'), inExclusiveRange(0, 1));
    expect(shown(tester, 'fourth'), greaterThan(0));
    expect(shown(tester, 'bar'), 0);
    await tester.pumpAndSettle();
    expect(shown(tester, 'bar'), 1);
  });

  testWidgets('reduce motion fades all pieces together', (tester) async {
    await pump(tester);
    entrance.value = const Entrance(EntrancePhase.playing, reduced: true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(shown(tester, 'fourth'), shown(tester, 'first'));
    expect(shown(tester, 'fourth'), greaterThan(0));
    await tester.pumpAndSettle();
  });

  testWidgets('a launch that ends without an entrance shows the pieces', (
    tester,
  ) async {
    await pump(tester);
    entrance.value = const Entrance(EntrancePhase.done);
    await tester.pump();
    expect(shown(tester, 'fourth'), 1);
  });

  testWidgets('only pieces with a radius give the picture an outline', (
    tester,
  ) async {
    await pump(tester);
    expect(entrance.hasPieces, isTrue);
    expect(entrance.outlines().single.width, 100);
    await tester.pumpWidget(const SizedBox());
    expect(entrance.hasPieces, isFalse);
  });
}
