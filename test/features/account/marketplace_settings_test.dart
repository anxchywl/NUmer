import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_fakes.dart';

const _key = 'muto_v1_u1_contacts';
final _baseUrl = Uri.https('127.0.0.1');

class _Server extends http.BaseClient {
  final requests = <String>[];
  final saves = <Map<String, Object?>>[];
  Map<String, Object?> contacts = {'telegram_username': 'student'};
  bool isOffline = false;
  Future<void>? answer;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add('${request.method} ${request.url.path}');
    if (isOffline) throw http.ClientException('offline');
    if (request.method == 'PATCH') {
      final body = (request as http.Request).body;
      saves.add(jsonDecode(body) as Map<String, Object?>);
      await answer;
      contacts = {...contacts, ...saves.last};
    }
    if (request.method == 'DELETE') {
      return http.StreamedResponse(const Stream.empty(), 204);
    }
    final Object data = request.url.path == '/api/v1/me'
        ? {
            'user_id': 'server-id',
            'display_name': 'Student',
            'is_verified': true,
            'is_admin': false,
            ...contacts,
          }
        : [
            {
              'seller_id': 'seller-1',
              'display_name': 'Timur',
              'blocked_at': '2026-01-02T03:04:05Z',
            },
          ];
    return http.StreamedResponse(
      Stream.value(
        utf8.encode(
          jsonEncode({
            'data': data,
            'meta': {'next_cursor': null},
          }),
        ),
      ),
      200,
    );
  }
}

void _test(
  String description,
  Future<void> Function(WidgetTester tester, _Server server) body,
) => testWidgets(description, (tester) async {
  final server = _Server();
  await http.runWithClient(() => body(tester, server), () => server);
});

Future<void> _pump(
  WidgetTester tester, {
  ModuleSession? session,
  Map<String, Object> stored = const {},
}) => pumpSettings(
  tester,
  const SettingsScreen(),
  marketplace: _baseUrl,
  session: session,
  stored: stored,
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester) =>
    _tap(tester, find.text('Marketplace'));

final _check = find.byTooltip('Save');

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

  testWidgets('no row while the marketplace is off', (tester) async {
    await pumpSettings(tester, const SettingsScreen());

    expect(find.text('Marketplace'), findsNothing);
  });

  _test('the row tells what is known without asking', (tester, server) async {
    await _pump(
      tester,
      stored: {
        _key: ['email', 'telegram'],
      },
    );

    expect(find.text('Telegram +1'), findsOneWidget);
    expect(server.requests, isEmpty);
  });

  _test('a load tells the row what buyers see', (tester, server) async {
    await _pump(tester);
    expect(find.text('Telegram'), findsNothing);

    await _open(tester);
    expect(server.requests, ['GET /api/v1/me']);
    expect(find.widgetWithText(TextField, 'student'), findsOneWidget);

    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    expect(find.text('Telegram'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(_key), ['telegram']);
  });

  _test('saving sends the change, closes and updates the row', (
    tester,
    server,
  ) async {
    await _pump(tester);
    await _open(tester);
    await tester.enterText(find.byType(TextField).last, '87010000101');
    await tester.pumpAndSettle();

    await _tap(tester, _check);

    expect(server.saves, [
      {'phone': '+77010000101', 'show_whatsapp': true},
    ]);
    expect(find.byType(NumerSheetBar), findsNothing);
    expect(find.text('Telegram +1'), findsOneWidget);
  });

  _test('a cleared contact asks for one again', (tester, server) async {
    await _pump(tester);
    await _open(tester);
    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();
    await _tap(tester, _check);

    expect(server.saves, [
      {'telegram_username': null},
    ]);
    expect(find.text('Add contacts'), findsOneWidget);
  });

  _test('a failed save keeps what was typed', (tester, server) async {
    await _pump(tester);
    await _open(tester);
    await tester.enterText(find.byType(TextField).first, 'another');
    await tester.pumpAndSettle();
    server.isOffline = true;

    await _tap(tester, _check);

    expect(find.textContaining('No connection'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'another'), findsOneWidget);
    server.isOffline = false;
    await _tap(tester, _check);
    expect(server.contacts['telegram_username'], 'another');
    expect(find.byType(NumerSheetBar), findsNothing);
  });

  _test('offline offers a retry', (tester, server) async {
    server.isOffline = true;
    await _pump(tester);
    await _open(tester);
    expect(find.textContaining('No connection'), findsOneWidget);

    server.isOffline = false;
    await _tap(tester, find.text('Retry'));

    expect(find.widgetWithText(TextField, 'student'), findsOneWidget);
  });

  _test('another account during a save writes nothing', (tester, server) async {
    final answer = Completer<void>();
    var uid = 'u1';
    await _pump(
      tester,
      session: ModuleSession(
        idToken: ({bool forceRefresh = false}) async => 'token',
        currentUid: () => uid,
        signOut: () async {},
      ),
    );
    await _open(tester);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    await tester.enterText(find.byType(TextField).first, 'another');
    await tester.pumpAndSettle();
    server.answer = answer.future;
    await tester.tap(_check);
    await tester.pump();

    uid = 'u2';
    answer.complete();
    await tester.pumpAndSettle();

    expect(server.saves, hasLength(1));
    expect(prefs.getKeys().where((key) => key.startsWith('muto_v1')), isEmpty);
  });

  _test('the check waits for a change', (tester, server) async {
    await _pump(tester);
    await _open(tester);
    bool isShown() => tester
        .widget<NumerSheetBarAction>(find.byType(NumerSheetBarAction).last)
        .isShown;
    expect(isShown(), isFalse);

    await tester.enterText(find.byType(TextField).first, 'another');
    await tester.pump();
    expect(isShown(), isTrue);

    await tester.enterText(find.byType(TextField).first, 'ab');
    await tester.pump();
    expect(isShown(), isFalse);
  });

  _test('typing leaves the field and done', (tester, server) async {
    await _pump(tester);
    await _open(tester);

    await tester.tap(find.byType(TextField).last);
    tester.view.viewInsets = const FakeViewPadding(bottom: 336);
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Blocked sellers'), findsNothing);
    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text('Blocked sellers'), findsOneWidget);
  });

  _test('the rules open in place and keep what was typed', (
    tester,
    server,
  ) async {
    await _pump(tester);
    await _open(tester);
    await tester.enterText(find.byType(TextField).first, 'another');
    await tester.pump();

    await _tap(tester, find.text('Community rules'));
    expect(find.text('Sell only what is yours to sell.'), findsOneWidget);
    expect(find.byType(BottomSheet), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'another'), findsOneWidget);
    expect(server.saves, isEmpty);
  });

  _test('a blocked seller can be unblocked', (tester, server) async {
    await _pump(tester);
    await _open(tester);
    expect(server.requests, hasLength(1));

    await _tap(tester, find.text('Blocked sellers'));
    expect(find.text('Timur'), findsOneWidget);
    await _tap(tester, find.text('Unblock'));

    expect(server.requests.last, startsWith('DELETE'));
    expect(find.text('Timur'), findsNothing);
    expect(find.text('Nobody'), findsOneWidget);
  });
}
