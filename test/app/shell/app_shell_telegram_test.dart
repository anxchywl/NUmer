import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/config/app_config.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/links/telegram_inbox.dart';
import 'package:numer_app/features/events/events.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/events/telegram/telegram_fakes.dart';
import 'shell_fakes.dart';

Future<void> _pump(
  WidgetTester tester,
  TelegramServer server, {
  bool visible = true,
}) async {
  SharedPreferences.setMockInitialValues({
    'app_config_v1': AppConfig(
      minSupportedBuild: 0,
      modules: {
        'events': ModuleFlag(
          enabled: visible,
          rollout: 100,
          allow: const [],
          minBuild: 0,
          baseUrl: eventsUrl,
        ),
      },
    ).toJson(),
  });
  await pumpShell(
    tester,
    AppConfigService(
      prefs: await SharedPreferences.getInstance(),
      fetch: () async => null,
      build: 10,
    ),
    session: server.session,
    registry: const [eventsModule],
  );
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  tearDown(TelegramInbox.instance.clear);

  telegramTest('the startup offer opens once over the settled shell', (
    tester,
    server,
  ) async {
    TelegramInbox.instance.add('older');
    TelegramInbox.instance.add(offerCode);
    await _pump(tester, server);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Link @aru?'), findsOneWidget);
    expect(server.requests, ['GET telegram-offers/$offerCode']);
    expect(TelegramInbox.instance.hasPending, isFalse);
  });

  telegramTest('hidden Events drops the link without a request', (
    tester,
    server,
  ) async {
    await _pump(tester, server, visible: false);
    TelegramInbox.instance.add(offerCode);
    await tester.pump();
    expect(TelegramInbox.instance.hasPending, isFalse);
    expect(find.byType(BottomSheet), findsNothing);
    expect(server.requests, isEmpty);
  });
}
