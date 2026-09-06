import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/groups/widgets/create_group_sheet.dart';
import 'package:numer_app/l10n/app_localizations.dart';

void main() {
  for (final (language, title) in [
    ('en', 'Create a group'),
    ('ru', 'Создать группу'),
    ('kk', 'Топ құру'),
  ]) {
    testWidgets('the create group title is localized in $language', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(language),
          home: const Scaffold(body: CreateGroupSheet()),
        ),
      );

      expect(find.text(title), findsOneWidget);
    });
  }
}
