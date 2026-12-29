import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../time_zones/session_storage.dart';
import 'settings_fakes.dart';

const _statusBar = 47.0;

void main() {
  useSessionStorage();

  setUp(
    () => PackageInfo.setMockInitialValues(
      appName: 'Numer',
      packageName: 'numer',
      version: '2.0.0',
      buildNumber: '20',
      buildSignature: '',
    ),
  );

  testWidgets('the page says who it is and what is set', (tester) async {
    await pumpSettings(tester, const SettingsScreen());

    for (final text in [
      'Aru Bek',
      'student@example.test',
      'Light',
      'English',
      'Monday',
      'Week goal',
      'All on',
      'Contact support',
      'Delete account',
      'Version 2.0.0',
    ]) {
      expect(
        find.text(text, skipOffstage: false),
        findsOneWidget,
        reason: text,
      );
    }
    expect(find.text('Sync'), findsNothing);
    expect(find.byTooltip('Sign out'), findsOneWidget);
  });

  testWidgets('the avatar opens the profile', (tester) async {
    await pumpSettings(tester, const SettingsScreen());

    await tester.tap(find.text('Aru Bek'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(NumerSheetBar, 'Profile'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Aru Bek'), findsOneWidget);
  });

  testWidgets('the title leaves with the page', (tester) async {
    await pumpSettings(
      tester,
      const SettingsScreen(),
      size: const Size(390, 480),
      padding: const EdgeInsets.only(top: _statusBar),
    );
    final title = find.text('Settings');
    expect(tester.getTopLeft(title).dy, greaterThanOrEqualTo(_statusBar));

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
    await tester.pumpAndSettle();

    expect(title.hitTestable(), findsNothing);
  });

  for (final row in settingsRows['en']!) {
    testWidgets('$row opens a pop-up under its name', (tester) async {
      await pumpSettings(tester, const SettingsScreen());

      await tester.ensureVisible(find.text(row));
      await tester.pump();
      await tester.tap(find.text(row));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(NumerSheetBar, row), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final language in ['en', 'ru', 'kk']) {
    testWidgets('every pop-up fits a small phone in $language', (tester) async {
      await pumpSettings(
        tester,
        const SettingsScreen(),
        language: language,
        size: const Size(320, 640),
        textScale: 1.3,
      );
      for (final row in settingsRows[language]!) {
        await tester.ensureVisible(find.text(row));
        await tester.pump();
        await tester.tap(find.text(row));
        await tester.pumpAndSettle();
        expect(find.widgetWithText(NumerSheetBar, row), findsOneWidget);
        expect(tester.takeException(), isNull, reason: row);
        await tester.tapAt(const Offset(160, 5));
        await tester.pumpAndSettle();
        expect(find.byType(NumerSheetBar), findsNothing);
      }
    });
  }
}
