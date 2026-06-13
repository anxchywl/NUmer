import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/groups/screens/create_group_screen.dart';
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
          home: const CreateGroupScreen(),
        ),
      );

      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text(title)),
        findsOneWidget,
      );
    });
  }
}
