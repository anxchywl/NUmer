import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

const termsAsset = 'docs/TERMS.md';
final _heading = RegExp(r'^\d+\) ');

// the title stands above the text, a line the owner has yet to fill says nothing
List<String> termsParagraphs(String text) => [
  for (final part in text.split(RegExp(r'\n\s*\n')).skip(1))
    if (part.trim().isNotEmpty && !part.contains('<')) part.trim(),
];

// the text ships with the app, so it can be read offline
Future<void> showTermsSheet(BuildContext context) async {
  final text = await rootBundle.loadString(termsAsset);
  if (!context.mounted) return;
  await showNumerSheet<void>(
    context,
    title: AppLocalizations.of(context)!.termsTitle,
    builder: (context) {
      final words = context.text.body;
      return Padding(
        padding: const EdgeInsets.only(bottom: NumerSpace.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: NumerSpace.md,
          children: [
            for (final part in termsParagraphs(text))
              Text(
                part.replaceFirst(_heading, ''),
                style: _heading.hasMatch(part)
                    ? context.text.sectionTitle
                    : words,
              ),
          ],
        ),
      );
    },
  );
}
