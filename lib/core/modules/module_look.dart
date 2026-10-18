import 'package:flutter/material.dart';

// a picture is only shown in the theme and language it was taken in
String moduleLookOf(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  final colour = scheme.primary.toARGB32().toRadixString(16);
  final language = Localizations.localeOf(context).languageCode;
  return '${scheme.brightness.name}_${colour}_$language';
}
