import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:numer_app/core/identity/module_session.dart';

const offerCode = '0123456789abcdefghij_-';
const telegramKey = 'events_telegram_v1_u1';
final eventsUrl = Uri.https('127.0.0.1');
final botUrl = Uri.https('127.0.0.1', '/bot');

class TelegramServer extends http.BaseClient {
  final requests = <String>[];
  final opened = <Uri>[];
  final refreshes = <bool>[];
  String? uid = 'u1';
  String? linked;
  String? conflict;
  bool offline = false;
  bool expired = false;
  bool opens = true;
  Future<void>? answer;
  Future<void>? launch;

  late final session = ModuleSession(
    currentUid: () => uid,
    idToken: ({bool forceRefresh = false}) async {
      refreshes.add(forceRefresh);
      return 'token';
    },
    signOut: () async {},
  );

  Future<bool> open(Uri url) async {
    opened.add(url);
    await launch;
    return opens;
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    expectSync(request.headers['Authorization'], 'Bearer token');
    final path = request.url.path.replaceFirst('/api/flutter/auth/', '');
    final method = request.method;
    requests.add('$method $path');
    await answer;
    if (offline) throw http.ClientException('offline');
    if (conflict != null) return _reply({'code': conflict}, 409);
    if (path == 'telegram-link') {
      if (method == 'POST') return _reply({'url': botUrl.toString()});
      expectSync(method, 'DELETE');
      linked = null;
      return _reply({});
    }
    if (path == 'telegram-offers/$offerCode') {
      if (expired) return _reply({'detail': 'expired'}, 404);
      if (method == 'POST') linked = '@aru';
      return _reply({
        'telegram_linked': linked != null,
        'telegram_name': linked ?? '@aru',
      });
    }
    expectSync(path, 'session');
    return _reply({'telegram_linked': linked != null, 'telegram_name': linked});
  }

  http.StreamedResponse _reply(Map<String, Object?> body, [int status = 200]) =>
      http.StreamedResponse(
        Stream.value(utf8.encode(jsonEncode(body))),
        status,
      );
}

void telegramTest(
  String description,
  Future<void> Function(WidgetTester, TelegramServer) body,
) => testWidgets(description, (tester) async {
  final server = TelegramServer();
  await http.runWithClient(() => body(tester, server), () => server);
});
