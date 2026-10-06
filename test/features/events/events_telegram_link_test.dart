import 'dart:async';

import 'package:events_feature/core/exceptions.dart' show NetworkException;
import 'package:events_feature/events_host.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/features/events/events_telegram_link.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

final _url = Uri.https('127.0.0.1', '/telegram');
final _link = find.byTooltip('Link Telegram');

Future<void> _pump(
  WidgetTester tester, {
  required Future<bool> Function() isLinked,
  required Future<Uri> Function() requestLink,
  required Future<bool> Function(Uri) open,
  String? Function()? currentUid,
}) => tester.pumpWidget(
  Provider<ModuleSession>(
    create: (_) => ModuleSession(
      idToken: ({bool forceRefresh = false}) async => 'token',
      currentUid: currentUid ?? () => 'u1',
      signOut: () async {},
    ),
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: NumerModuleScaffold(
        title: 'Events',
        actions: [
          EventsTelegramLink(
            isLinked: isLinked,
            requestLink: requestLink,
            open: open,
          ),
        ],
        body: const SizedBox(),
      ),
    ),
  ),
);

void _resume(WidgetTester tester) {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
}

void main() {
  testWidgets('the icon shows once the account is known to be unlinked', (
    tester,
  ) async {
    final status = Completer<bool>();
    await _pump(
      tester,
      isLinked: () => status.future,
      requestLink: () async => _url,
      open: (_) async => true,
    );
    await tester.pump();
    expect(_link, findsNothing);

    status.complete(false);
    await tester.pumpAndSettle();
    expect(_link, findsOneWidget);
  });

  testWidgets('linking launches the URL and checks once when the app resumes', (
    tester,
  ) async {
    final launch = Completer<bool>();
    final opened = <Uri>[];
    var linked = false;
    var reads = 0;
    await _pump(
      tester,
      isLinked: () async {
        reads++;
        return linked;
      },
      requestLink: () async => _url,
      open: (url) {
        opened.add(url);
        return launch.future;
      },
    );
    await tester.pumpAndSettle();
    await tester.tap(_link);
    await tester.pumpAndSettle();
    expect(opened, [_url]);
    expect(reads, 1);

    linked = true;
    _resume(tester);
    launch.complete(true);
    await tester.pumpAndSettle();
    expect(find.text('Telegram is linked.'), findsOneWidget);
    expect(reads, 2);
    _resume(tester);
    await tester.pumpAndSettle();
    expect(reads, 2);
    expect(_link, findsNothing);
  });

  testWidgets('a failed resume status check shows an error and hides it', (
    tester,
  ) async {
    var resumed = false;
    await _pump(
      tester,
      isLinked: () async {
        if (resumed) throw const NetworkException('offline');
        return false;
      },
      requestLink: () async => _url,
      open: (_) async => true,
    );
    await tester.pumpAndSettle();
    await tester.tap(_link);
    await tester.pumpAndSettle();

    resumed = true;
    _resume(tester);
    await tester.pumpAndSettle();

    expect(find.text('Could not open Telegram. Try again.'), findsOneWidget);
    expect(_link, findsNothing);
  });

  testWidgets('a conflict confirms Telegram is linked', (tester) async {
    await _pump(
      tester,
      isLinked: () async => false,
      requestLink: () async => throw const ConflictException('already linked'),
      open: (_) async => throw StateError('unexpected launch'),
    );
    await tester.pumpAndSettle();
    await tester.tap(_link);
    await tester.pumpAndSettle();

    expect(find.text('Telegram is linked.'), findsOneWidget);
    expect(_link, findsNothing);
  });

  for (final (scenario, error) in [
    ('already linked', null),
    ('status is unavailable', StateError('session unavailable')),
  ]) {
    testWidgets('no icon if $scenario', (tester) async {
      await _pump(
        tester,
        isLinked: () async => error == null ? true : throw error,
        requestLink: () async => _url,
        open: (_) async => true,
      );
      await tester.pumpAndSettle();
      expect(_link, findsNothing);
    });
  }

  testWidgets('a failed launcher shows an error', (tester) async {
    await _pump(
      tester,
      isLinked: () async => false,
      requestLink: () async => _url,
      open: (_) async => false,
    );
    await tester.pumpAndSettle();
    await tester.tap(_link);
    await tester.pumpAndSettle();

    expect(find.text('Could not open Telegram. Try again.'), findsOneWidget);
  });

  testWidgets('a late link response cannot launch after switching accounts', (
    tester,
  ) async {
    final link = Completer<Uri>();
    final opened = <Uri>[];
    var uid = 'u1';
    await _pump(
      tester,
      currentUid: () => uid,
      isLinked: () async => false,
      requestLink: () => link.future,
      open: (url) async {
        opened.add(url);
        return true;
      },
    );
    await tester.pumpAndSettle();
    await tester.tap(_link);
    await tester.pumpAndSettle();
    uid = 'u2';
    link.complete(_url);
    await tester.pumpAndSettle();

    expect(opened, isEmpty);
  });
}
