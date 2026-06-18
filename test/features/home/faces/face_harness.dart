import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:numer_app/features/home/grid/home_widget.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

const faceSizes = HomeWidgetSize.values;

Future<void> pumpFace(
  WidgetTester tester,
  Widget face, {
  Locale locale = const Locale('en'),
  Brightness brightness = Brightness.light,
  double textScale = 1,
  bool reduceMotion = false,
  TargetPlatform platform = TargetPlatform.android,
  List<SingleChildWidget> providers = const [],
}) async {
  await initializeDateFormatting();
  Widget app = MaterialApp(
    theme: NumerTheme.build(
      seed: Colors.indigo,
      brightness: brightness,
    ).copyWith(platform: platform),
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
        disableAnimations: reduceMotion,
      ),
      child: child!,
    ),
    home: Scaffold(body: Center(child: face)),
  );
  if (providers.isNotEmpty) {
    app = MultiProvider(providers: providers, child: app);
  }
  await tester.pumpWidget(app);
  await tester.pump();
}

// the languages, both themes and the largest text, an overflow fails the test
void testFaceFits(String name, Widget Function(HomeWidgetSize size) build) {
  for (final (language, brightness) in [
    ('en', Brightness.dark),
    ('ru', Brightness.light),
    ('kk', Brightness.dark),
  ]) {
    testWidgets('$name fits in $language, ${brightness.name}, large text', (
      tester,
    ) async {
      for (final size in faceSizes) {
        await pumpFace(
          tester,
          build(size),
          locale: Locale(language),
          brightness: brightness,
          textScale: 1.3,
        );
        expect(tester.takeException(), isNull, reason: '$size');
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('$name fits a grid that scales it down to 320 points', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final size in faceSizes) {
      await pumpFace(
        tester,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: FittedBox(child: build(size)),
        ),
      );
      expect(tester.takeException(), isNull, reason: '$size');
    }
    await tester.pumpWidget(const SizedBox());
  });
}
