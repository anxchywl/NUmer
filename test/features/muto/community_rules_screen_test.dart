import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/muto/muto.dart';
import 'package:numer_app/l10n/app_localizations.dart';

void main() {
  for (final locale in [const Locale('en'), const Locale('ru')]) {
    testWidgets('shows the five rules and footer in ${locale.languageCode}', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const CommunityRulesScreen(askToAccept: false),
        ),
      );
      await tester.pumpAndSettle();

      final strings = lookupAppLocalizations(locale);
      expect(find.text(strings.communityRulesTitle), findsOneWidget);
      final rules = [
        strings.communityRule1,
        strings.communityRule2,
        strings.communityRule3,
        strings.communityRule4,
        strings.communityRule5,
      ];
      for (final (index, rule) in rules.indexed) {
        expect(
          find.descendant(
            of: find.widgetWithText(Row, '${index + 1}.'),
            matching: find.text(rule),
          ),
          findsOneWidget,
        );
      }
      expect(find.text(strings.communityRulesFooter), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
      expect(find.text(strings.communityRulesAccept), findsNothing);
    });
  }
}
