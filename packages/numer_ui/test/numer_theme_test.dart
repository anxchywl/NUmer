import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';

const _seed = Color.fromARGB(255, 68, 138, 255);

void main() {
  for (final brightness in Brightness.values) {
    group(brightness.name, () {
      final theme = NumerTheme.build(seed: _seed, brightness: brightness);
      final scheme = ColorScheme.fromSeed(
        seedColor: _seed,
        brightness: brightness,
      );

      test('keeps the seeded material 3 scheme and semantic colours', () {
        final colors = brightness == Brightness.dark
            ? NumerColors.dark
            : NumerColors.light;

        expect(theme.useMaterial3, isTrue);
        expect(theme.colorScheme.primary, scheme.primary);
        expect(theme.extension<NumerColors>(), colors);
      });

      test('sheets, app bars and the floating action are flat', () {
        final sheet = theme.bottomSheetTheme;
        final shape = sheet.shape! as RoundedRectangleBorder;

        expect(
          shape.borderRadius,
          const BorderRadius.vertical(top: Radius.circular(20)),
        );
        expect(sheet.backgroundColor, scheme.surfaceContainerLow);
        expect(sheet.modalBackgroundColor, scheme.surfaceContainerLow);
        expect(sheet.showDragHandle, isNull);
        expect(theme.appBarTheme.scrolledUnderElevation, 0);
        expect(theme.floatingActionButtonTheme.elevation, 0);
        expect(theme.floatingActionButtonTheme.highlightElevation, 0);
      });

      test('a switch keeps the scheme colours', () {
        expect(theme.switchTheme.thumbColor, isNull);
        expect(theme.switchTheme.trackColor, isNull);
      });

      testWidgets('a filled button is a soft pill 52 high', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: Center(
                child: FilledButton(onPressed: () {}, child: const Text('Go')),
              ),
            ),
          ),
        );
        final surface = find.descendant(
          of: find.byType(FilledButton),
          matching: find.byType(Material),
        );
        final words = tester.renderObject<RenderParagraph>(find.text('Go'));

        final pill = tester.widget<DecoratedBox>(
          find
              .descendant(of: surface, matching: find.byType(DecoratedBox))
              .first,
        );

        expect(tester.getSize(surface).height, 52);
        expect(
          (pill.decoration as BoxDecoration).color,
          scheme.primaryContainer,
        );
        expect(words.text.style!.color, scheme.onPrimaryContainer);
        expect(words.text.style!.fontSize, 16);
      });

      testWidgets('a press shrinks the button and it springs back', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: Center(
                child: FilledButton(onPressed: () {}, child: const Text('Go')),
              ),
            ),
          ),
        );
        double width() => tester.getRect(find.text('Go')).width;
        final still = width();

        final press = await tester.press(find.text('Go'));
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pump(const Duration(milliseconds: 200));
        expect(width(), lessThan(still));

        await press.up();
        await tester.pumpAndSettle();
        expect(width(), closeTo(still, 0.1));
      });

      testWidgets('a text field is filled and outlined only on focus', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: const Scaffold(body: TextField()),
          ),
        );
        InputDecoration decoration() => tester
            .widget<InputDecorator>(find.byType(InputDecorator))
            .decoration;
        final idle = decoration().enabledBorder! as OutlineInputBorder;
        final focused = decoration().focusedBorder! as OutlineInputBorder;

        expect(decoration().filled, isTrue);
        expect(decoration().fillColor, scheme.surfaceContainerHighest);
        expect(idle.borderSide, BorderSide.none);
        expect(idle.borderRadius, BorderRadius.circular(28));
        expect(focused.borderSide.color, scheme.primary);
        expect(focused.borderSide.width, 2);
        expect(focused.isOutline, isFalse);
      });

      for (final error in [null, 'Required']) {
        testWidgets('the floating label stays inside the fill, error $error', (
          tester,
        ) async {
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Scaffold(
                body: Center(
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'Email',
                      errorText: error,
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.tap(find.byType(TextField));
          await tester.enterText(find.byType(TextField), 'a@nu.edu.kz');
          await tester.pumpAndSettle();
          final field = tester.getRect(find.byType(TextField));
          final label = tester.getRect(find.text('Email'));
          final input = tester.getRect(find.byType(EditableText));

          expect(label.top, greaterThanOrEqualTo(field.top + 4));
          expect(label.bottom, lessThanOrEqualTo(input.top));
          expect(input.bottom, lessThanOrEqualTo(field.top + 56));
          if (error == null) expect(field.height, 56);
        });
      }
    });
  }
}
