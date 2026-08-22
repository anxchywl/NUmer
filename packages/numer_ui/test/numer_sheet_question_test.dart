import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';

const _yes = 'Delete';
const _tall = 400.0;

class _Form extends StatelessWidget {
  const _Form({required this.answers, required this.closesSheet});

  final List<bool> answers;
  final bool closesSheet;

  Future<void> _ask(BuildContext context) async {
    answers.add(
      await showNumerConfirm(
        context,
        title: 'Delete Read?',
        body: 'Its history goes too.',
        confirmLabel: _yes,
        destructive: true,
        closesSheet: closesSheet,
      ),
    );
    if (answers.last && closesSheet && context.mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _tall,
    child: Column(
      children: [
        const TextField(),
        TextButton(onPressed: () => _ask(context), child: const Text('bin')),
      ],
    ),
  );
}

Future<List<bool>> _open(
  WidgetTester tester, {
  bool closesSheet = false,
  bool isStill = false,
  bool hasHandle = false,
  Size? size,
  double textScale = 1,
}) async {
  final answers = <bool>[];
  if (size != null) {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
  }
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: isStill,
          textScaler: TextScaler.linear(textScale),
        ),
        child: child!,
      ),
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showNumerCappedSheet<void>(
              context: context,
              showDragHandle: hasHandle,
              isPageColoured: !hasHandle,
              scrolls: true,
              builder: (_) => _Form(answers: answers, closesSheet: closesSheet),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), 'typed');
  await tester.tap(find.text('bin'));
  await tester.pump();
  return answers;
}

double _height(WidgetTester tester) =>
    tester.getSize(find.byType(NumerSheetQuestionHost)).height;

void main() {
  testWidgets('an open sheet turns into the question', (tester) async {
    await _open(tester);
    expect(find.byType(BottomSheet), findsOneWidget);
    final heights = [_height(tester)];
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 60));
      heights.add(_height(tester));
    }
    await tester.pumpAndSettle();
    heights.add(_height(tester));

    expect(heights.first, _tall);
    expect(heights, heights.toList()..sort((a, b) => b.compareTo(a)));
    expect(heights.toSet().length, greaterThan(3));
    expect(find.text('Delete Read?').hitTestable(), findsOneWidget);
    expect(find.text('bin').hitTestable(), findsNothing);
  });

  testWidgets('cancel and back bring back what was typed', (tester) async {
    final answers = await _open(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(answers, [false]);
    expect(_height(tester), _tall);
    expect(find.text('typed'), findsOneWidget);
    expect(find.text('Delete Read?'), findsNothing);

    await tester.tap(find.text('bin'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(answers, [false, false]);
    expect(find.text('typed'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('a tap outside closes the sheet and means no', (tester) async {
    final answers = await _open(tester);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(answers, [false]);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('a pull closes the sheet and means no', (tester) async {
    final answers = await _open(tester);
    await tester.pumpAndSettle();
    await tester.drag(find.text('Delete Read?'), const Offset(0, 300));
    await tester.pumpAndSettle();

    expect(answers, [false]);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('a yes that closes never shows the form again', (tester) async {
    final answers = await _open(tester, closesSheet: true);
    await tester.pumpAndSettle();
    await tester.tap(find.text(_yes));
    await tester.tap(find.text(_yes));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('bin').hitTestable(), findsNothing);
    expect(_height(tester), lessThan(_tall));
    await tester.pumpAndSettle();

    expect(answers, [true]);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('a yes that stays turns the sheet back', (tester) async {
    final answers = await _open(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text(_yes));
    await tester.pumpAndSettle();

    expect(answers, [true]);
    expect(find.text('bin').hitTestable(), findsOneWidget);
  });

  testWidgets('reduced motion turns at once', (tester) async {
    await _open(tester, isStill: true);
    await tester.pump();

    final height = _height(tester);
    expect(height, lessThan(_tall));
    await tester.pumpAndSettle();
    expect(_height(tester), height);
  });

  testWidgets('fits a narrow screen with large text', (tester) async {
    await _open(
      tester,
      size: const Size(320, 480),
      textScale: 1.3,
      hasHandle: true,
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Cancel').hitTestable(), findsOneWidget);
  });
}
