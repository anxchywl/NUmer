import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/sync_service.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/shared/widgets/sheet_bar.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'settings_fakes.dart';

const _statusBar = 47.0;

void main() {
  setUp(
    () => PackageInfo.setMockInitialValues(
      appName: 'Numer',
      packageName: 'numer',
      version: '2.0.0',
      buildNumber: '20',
      buildSignature: '',
    ),
  );

  testWidgets('five rows say what they hold', (tester) async {
    await pumpSettings(tester, const SettingsScreen());

    for (final text in [
      'Aru Bek',
      'student@example.test',
      'Profile',
      'Biology',
      'Appearance',
      'Light',
      'Notifications',
      'All on',
      'Data',
      'Synced',
      'About',
      '2.0.0',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('a running sync shows a spinner', (tester) async {
    await pumpSettings(
      tester,
      const SettingsScreen(),
      sync: SettingsSync(SyncStatus.syncing),
      settles: false,
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('the title leaves with the page', (tester) async {
    await pumpSettings(
      tester,
      const SettingsScreen(),
      size: const Size(390, 480),
      padding: const EdgeInsets.only(top: _statusBar),
    );
    final title = find.text('Account & settings');
    expect(tester.getTopLeft(title).dy, greaterThanOrEqualTo(_statusBar));

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
    await tester.pumpAndSettle();

    expect(title.hitTestable(), findsNothing);
  });

  for (final row in [
    'Profile',
    'Appearance',
    'Notifications',
    'Data',
    'About',
  ]) {
    testWidgets('$row opens a pop-up under its name', (tester) async {
      await pumpSettings(tester, const SettingsScreen());

      await tester.tap(find.text(row));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(SheetBar, row), findsOneWidget);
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
        await tester.tap(find.text(row));
        await tester.pumpAndSettle();
        expect(find.widgetWithText(SheetBar, row), findsOneWidget);
        expect(tester.takeException(), isNull, reason: row);
        await tester.tapAt(const Offset(160, 5));
        await tester.pumpAndSettle();
        expect(find.byType(SheetBar), findsNothing);
      }
    });
  }
}
