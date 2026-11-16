import 'dart:async';

import 'package:events_feature/core/exceptions.dart' show NetworkException;
import 'package:events_feature/events_host.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/features/events/events_telegram_menu.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

final _url = Uri.https('127.0.0.1', '/telegram');
final _link = find.widgetWithText(MenuItemButton, 'Link Telegram');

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
          EventsTelegramMenu(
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

Future<void> _tapMore(WidgetTester tester) async {
  await tester.tap(find.byTooltip('More'));
  await tester.pumpAndSettle();
}

void _resume(WidgetTester tester) {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
}

void main() {
  testWidgets(
    'more reads status lazily and opens only when linking is available',
    (tester) async {
      final status = Completer<bool>();
      var reads = 0;
      await _pump(
        tester,
        isLinked: () {
          reads++;
          return status.future;
        },
        requestLink: () async => _url,
        open: (_) async => true,
      );

      expect(reads, 0);
      await _tapMore(tester);
      expect(reads, 1);
      expect(_link, findsNothing);
      status.complete(false);
      await tester.pumpAndSettle();
      expect(tester.widget<MenuItemButton>(_link).onPressed, isNotNull);
    },
  );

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
    await _tapMore(tester);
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
    expect(find.byTooltip('More'), findsNothing);
    expect(_link, findsNothing);
  });

  testWidgets('a failed resume status check shows an error and hides more', (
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
    await _tapMore(tester);
    await tester.tap(_link);
    await tester.pumpAndSettle();

    resumed = true;
    _resume(tester);
    await tester.pumpAndSettle();

    expect(find.text('Could not open Telegram. Try again.'), findsOneWidget);
    expect(find.byTooltip('More'), findsNothing);
  });

  testWidgets('a conflict confirms Telegram is linked', (tester) async {
    await _pump(
      tester,
      isLinked: () async => false,
      requestLink: () async => throw const ConflictException('already linked'),
      open: (_) async => throw StateError('unexpected launch'),
    );
    await _tapMore(tester);
    await tester.tap(_link);
    await tester.pumpAndSettle();

    expect(find.text('Telegram is linked.'), findsOneWidget);
    expect(find.byTooltip('More'), findsNothing);
    expect(_link, findsNothing);
  });

  for (final (scenario, error) in [
    ('already linked', null),
    ('status is unavailable', StateError('session unavailable')),
  ]) {
    testWidgets('more hides without opening if $scenario', (tester) async {
      final status = Completer<bool>();
      await _pump(
        tester,
        isLinked: () => status.future,
        requestLink: () async => _url,
        open: (_) async => true,
      );
      final anchor = tester.widget<MenuAnchor>(find.byType(MenuAnchor));
      await _tapMore(tester);
      expect(anchor.controller!.isOpen, isFalse);
      expect(_link, findsNothing);

      if (error == null) {
        status.complete(true);
      } else {
        status.completeError(error);
      }
      await tester.pumpAndSettle();

      expect(find.byTooltip('More'), findsNothing);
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
    await _tapMore(tester);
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
    await _tapMore(tester);
    await tester.tap(_link);
    await tester.pumpAndSettle();
    uid = 'u2';
    link.complete(_url);
    await tester.pumpAndSettle();

    expect(opened, isEmpty);
  });
}
