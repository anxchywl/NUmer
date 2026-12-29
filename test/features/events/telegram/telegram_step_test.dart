import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/events/events.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../account/settings_fakes.dart';
import 'telegram_fakes.dart';

Future<void> _pump(
  WidgetTester tester,
  TelegramServer server, {
  String? code,
}) => pumpSettings(
  tester,
  Scaffold(
    body: TelegramStep(uid: 'u1', code: code, open: server.open),
  ),
  events: eventsUrl,
  session: server.session,
);

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void _resume(WidgetTester tester) {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
}

void main() {
  telegramTest('returning from the bot checks once without a tap', (
    tester,
    server,
  ) async {
    await _pump(tester, server);
    _resume(tester);
    await _tap(tester, 'Link Telegram');
    expect(server.opened, [botUrl]);
    expect(server.requests, ['GET session', 'POST telegram-link']);
    server.linked = '@aru';
    _resume(tester);
    await tester.pumpAndSettle();
    expect(find.text('@aru'), findsOneWidget);
    expect(find.text('Unlink'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(telegramKey), ['@aru']);
    _resume(tester);
    await tester.pumpAndSettle();
    expect(server.requests, [
      'GET session',
      'POST telegram-link',
      'GET session',
    ]);
  });

  telegramTest('a failed launch leaves another try', (tester, server) async {
    server.opens = false;
    await _pump(tester, server);
    await _tap(tester, 'Link Telegram');
    expect(find.textContaining('Could not link'), findsOneWidget);
    _resume(tester);
    await tester.pumpAndSettle();
    expect(server.requests, hasLength(2));
  });

  telegramTest('an offer waits for consent and only then remembers its name', (
    tester,
    server,
  ) async {
    await _pump(tester, server, code: offerCode);
    expect(find.text('Link @aru?'), findsOneWidget);
    expect(
      find.text('Only if you opened this yourself in the bot.'),
      findsOneWidget,
    );
    expect(server.requests, ['GET telegram-offers/$offerCode']);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(telegramKey), isEmpty);
    await _tap(tester, 'Link');
    expect(server.requests.last, 'POST telegram-offers/$offerCode');
    expect(find.text('@aru'), findsOneWidget);
    expect(find.text('Unlink'), findsOneWidget);
    expect(prefs.getStringList(telegramKey), ['@aru']);
  });

  telegramTest('an existing link never asks again', (tester, server) async {
    server.linked = '@aru';
    await _pump(tester, server, code: offerCode);
    expect(find.text('Link @aru?'), findsNothing);
    expect(find.text('@aru'), findsOneWidget);
    expect(find.text('Unlink'), findsOneWidget);
    expect(server.requests, hasLength(1));
  });

  for (final atAccept in [false, true]) {
    telegramTest('expired at accept: $atAccept, restart in the bot', (
      tester,
      server,
    ) async {
      server.expired = !atAccept;
      await _pump(tester, server, code: offerCode);
      if (atAccept) {
        server.expired = true;
        await _tap(tester, 'Link');
      }
      expect(find.text('This link has expired'), findsOneWidget);
      final launch = Completer<void>();
      server.launch = launch.future;
      await tester.tap(find.text('Link Telegram'));
      await tester.pump();
      expect(server.opened, [botUrl]);
      server.linked = '@aru';
      _resume(tester);
      launch.complete();
      await tester.pumpAndSettle();
      expect(server.requests.last, 'GET session');
      expect(find.text('@aru'), findsOneWidget);
    });
  }

  for (final (code, text) in [
    ('telegram_taken', 'This Telegram is linked to another NUmer account.'),
    ('numer_taken', 'Another Telegram is linked to this NUmer account.'),
    ('account_deleted', 'This account has been deleted.'),
  ]) {
    telegramTest('shows the reason for $code', (tester, server) async {
      await _pump(tester, server, code: offerCode);
      server.conflict = code;
      await _tap(tester, 'Link');
      expect(find.text(text), findsOneWidget);
      expect(find.text('Unlink'), findsNothing);
    });
  }

  telegramTest('a late accept cannot update a different account', (
    tester,
    server,
  ) async {
    await _pump(tester, server, code: offerCode);
    final pending = Completer<void>();
    server.answer = pending.future;
    await tester.tap(find.text('Link'));
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(FilledButton),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    server.uid = 'u2';
    pending.complete();
    await tester.pump();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(telegramKey), isEmpty);
    expect(prefs.containsKey('events_telegram_v1_u2'), isFalse);
    expect(find.text('Unlink'), findsNothing);
  });

  telegramTest('switching while requesting a link never opens the bot', (
    tester,
    server,
  ) async {
    await _pump(tester, server);
    final pending = Completer<void>();
    server.answer = pending.future;
    await tester.tap(find.text('Link Telegram'));
    await tester.pump();
    server.uid = 'u2';
    pending.complete();
    await tester.pump();
    expect(server.opened, isEmpty);
  });
}
