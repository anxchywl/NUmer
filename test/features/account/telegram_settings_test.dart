import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../events/telegram/telegram_fakes.dart';
import 'settings_fakes.dart';

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.text('Telegram'));
  await tester.pumpAndSettle();
}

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

  testWidgets('no Telegram row without Events or its URL', (tester) async {
    await pumpSettings(tester, const SettingsScreen(), events: Uri());
    expect(find.text('Telegram'), findsNothing);
  });

  telegramTest('the first panel uses only the remembered account', (
    tester,
    server,
  ) async {
    await pumpSettings(
      tester,
      const SettingsScreen(),
      marketplace: eventsUrl,
      events: eventsUrl,
      stored: {
        telegramKey: ['@aru'],
      },
    );
    expect(
      tester.getTopLeft(find.text('Telegram')).dy,
      greaterThan(tester.getTopLeft(find.text('Marketplace')).dy),
    );
    expect(find.text('@aru'), findsOneWidget);
    expect(server.requests, isEmpty);
    expect(server.refreshes, isEmpty);
  });

  telegramTest('each visit checks again and updates the row', (
    tester,
    server,
  ) async {
    await pumpSettings(tester, const SettingsScreen(), events: eventsUrl);
    expect(find.text('Link'), findsNothing);
    expect(server.requests, isEmpty);
    await _open(tester);
    expect(find.text('Link Telegram'), findsOneWidget);
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    expect(find.text('Link'), findsOneWidget);

    server.linked = '@new';
    await _open(tester);
    expect(find.text('Unlink'), findsOneWidget);
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    expect(find.text('@new'), findsOneWidget);
    expect(server.requests, ['GET session', 'GET session']);
  });

  telegramTest('unlink asks in place, back cancels and yes updates the row', (
    tester,
    server,
  ) async {
    server.linked = '@aru';
    await pumpSettings(tester, const SettingsScreen(), events: eventsUrl);
    await _open(tester);
    await tester.tap(find.text('Unlink'));
    await tester.pumpAndSettle();
    expect(find.text('Unlink Telegram?'), findsOneWidget);
    expect(find.byType(BottomSheet), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(server.requests, ['GET session']);
    await tester.tap(find.text('Unlink'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Unlink'));
    await tester.pumpAndSettle();
    expect(server.requests.last, 'DELETE telegram-link');
    expect(find.text('Link Telegram'), findsOneWidget);
    expect(find.text('@aru'), findsNothing);
    expect(find.text('Link'), findsOneWidget);
  });

  telegramTest('first load waits quietly, offline retries', (
    tester,
    server,
  ) async {
    final pending = Completer<void>();
    server.answer = pending.future;
    await pumpSettings(tester, const SettingsScreen(), events: eventsUrl);
    await _open(tester);
    expect(find.byType(NumerSkeletonShape), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    server.offline = true;
    pending.complete();
    await tester.pumpAndSettle();
    expect(find.textContaining('No connection'), findsOneWidget);
    server.offline = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Link Telegram'), findsOneWidget);
  });

  telegramTest('offline keeps the last name but retries before unlinking', (
    tester,
    server,
  ) async {
    server.offline = true;
    await pumpSettings(
      tester,
      const SettingsScreen(),
      events: eventsUrl,
      stored: {
        telegramKey: ['@old'],
      },
    );
    await _open(tester);
    expect(find.text('@old'), findsNWidgets(2));
    expect(find.text('Unlink'), findsNothing);
    server.offline = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Link Telegram'), findsOneWidget);
    expect(find.text('@old'), findsNothing);
  });

  telegramTest('no cache writes after a switch during load', (
    tester,
    server,
  ) async {
    final pending = Completer<void>();
    server.answer = pending.future;
    server.linked = '@aru';
    await pumpSettings(
      tester,
      const SettingsScreen(),
      events: eventsUrl,
      session: server.session,
    );
    await _open(tester);
    server.uid = 'u2';
    pending.complete();
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey(telegramKey), isFalse);
    expect(find.text('@aru'), findsNothing);
  });
}
