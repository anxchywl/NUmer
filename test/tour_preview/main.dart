import 'package:flutter/material.dart';
import 'package:numer_app/app/modules/module_registry.dart';
import 'package:numer_app/app/tour/tour_layer.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';

void main() {
  const locale = String.fromEnvironment('LANG', defaultValue: 'en');
  const dark = bool.fromEnvironment('DARK');
  const autoplay = bool.fromEnvironment('AUTOPLAY');
  const accent = Color(0xFF448AFF);
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: NumerTheme.build(
        seed: accent,
        brightness: dark ? Brightness.dark : Brightness.light,
      ),
      locale: Locale(locale),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: TourLayer(
          accent: accent,
          modules: moduleRegistry,
          autoplay: autoplay,
          onFinished: () {},
        ),
      ),
    ),
  );
}
