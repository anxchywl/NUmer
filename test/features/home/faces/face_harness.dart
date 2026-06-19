import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/home/faces/home_face.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

class FaceCalls {
  final opened = <String>[];

  HomeActions actions({Set<String> openableModules = const {}}) => HomeActions(
    openStudy: () => opened.add('study'),
    openHabits: () => opened.add('habits'),
    openGroups: () => opened.add('groups'),
    openGpa: () => opened.add('gpa'),
    openableModules: openableModules,
    openUpcoming: (_, item) {
      opened.add('${item.moduleId}:${item.id}');
      return true;
    },
    openInModule: (_, _) => false,
  );
}

Future<void> pumpFace(
  WidgetTester tester,
  Widget face, {
  List<SingleChildWidget> providers = const [],
  Locale locale = const Locale('en'),
  Brightness brightness = Brightness.light,
  double textScale = 1,
  bool reduceMotion = true,
}) => tester.pumpWidget(
  MultiProvider(
    providers: [Provider<Object?>.value(value: null), ...providers],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: NumerTheme.build(
        seed: const Color.fromARGB(255, 68, 138, 255),
        brightness: brightness,
      ).copyWith(platform: TargetPlatform.android),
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
    ),
  ),
);

// the default test font is one em wide per letter, no real text fits with it
Future<void> loadRoboto() async {
  final fonts =
      '${Platform.environment['FLUTTER_ROOT']}'
      '/bin/cache/artifacts/material_fonts';
  final roboto = FontLoader('Roboto');
  for (final weight in ['Regular', 'Medium', 'Bold']) {
    roboto.addFont(
      File(
        '$fonts/Roboto-$weight.ttf',
      ).readAsBytes().then(ByteData.sublistView),
    );
  }
  await roboto.load();
}

Future<AppLocalizations> l10nOf(String code) =>
    AppLocalizations.delegate.load(Locale(code));

// a tile draws itself in every language, brightness and with large text
Future<void> expectFits(
  WidgetTester tester,
  Widget Function(AppLocalizations) face,
) async {
  await tester.runAsync(loadRoboto);
  for (final code in const ['en', 'ru', 'kk']) {
    final l10n = await l10nOf(code);
    for (final (brightness, scale) in const [
      (Brightness.light, 1.0),
      (Brightness.dark, 1.3),
    ]) {
      await pumpFace(
        tester,
        face(l10n),
        locale: Locale(code),
        brightness: brightness,
        textScale: scale,
      );
      expect(tester.takeException(), isNull, reason: '$code $brightness');
    }
  }
}
