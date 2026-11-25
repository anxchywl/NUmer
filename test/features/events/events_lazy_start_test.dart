import 'dart:async';
import 'dart:convert';

import 'package:events_feature/app.dart';
import 'package:events_feature/core/api_client.dart';
import 'package:events_feature/core/auth_store.dart';
import 'package:events_feature/core/cache_store.dart';
import 'package:events_feature/core/exceptions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/app/modules/module_registry.dart';
import 'package:numer_app/app/modules/open_module.dart';
import 'package:numer_app/core/config/app_config.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/campus/campus.dart';
import 'package:numer_app/features/events/events_module_body.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/module_fakes.dart';

final _baseUrl = Uri.https('127.0.0.1', '');
const _sessionPath = '/api/flutter/auth/session';
const _eventsPath = '/api/flutter/events';
final _event = {
  'id': 1,
  'public_token': 'open-day',
  'title': 'Open day',
  'description': 'Explore campus',
  'event_date': '2099-05-01',
  'event_time': '18:00',
  'location': 'Block C',
  'category': 'Campus',
  'organizer_name': 'Student council',
  'status': 'approved',
};

class _EventsClient extends http.BaseClient {
  _EventsClient({this.role = 'user', this.events = const []});

  final String role;
  final List<Map<String, Object>> events;
  final requests = <http.BaseRequest>[];
  Future<void>? loadingEvents;
  bool offline = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request);
    if (request.url.path.startsWith(_eventsPath)) {
      await loadingEvents;
    }
    if (offline &&
        (request.url.path == _eventsPath ||
            request.url.path == '$_eventsPath/pending')) {
      throw http.ClientException('offline');
    }
    final Object body = switch (request.url.path) {
      _sessionPath => {'user_id': 7, 'role': role, 'is_verified': true},
      _eventsPath => events,
      _ => [],
    };
    return http.StreamedResponse(
      Stream.value(utf8.encode(jsonEncode(body))),
      200,
    );
  }
}

Future<void> _pumpCampus(
  WidgetTester tester,
  _EventsClient client, {
  ModuleSession Function()? createSession,
}) async {
  await tester.binding.setSurfaceSize(const Size(430, 920));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  setApiClientForTesting(client);
  addTearDown(() => setApiClientForTesting(http.Client()));
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await AuthStore.init();
  await CacheStore.init();
  await AuthStore.clear();
  resetEventsFeatureRuntimeForTesting();
  await prefs.setString(
    'app_config_v1',
    AppConfig(
      minSupportedBuild: 0,
      modules: {
        'events': ModuleFlag(
          enabled: true,
          rollout: 0,
          allow: const ['u1'],
          minBuild: 0,
          baseUrl: _baseUrl,
        ),
      },
    ).toJson(),
  );
  final config = AppConfigService(
    prefs: prefs,
    fetch: () async => null,
    build: 1,
  );
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>(create: (_) => FakeAppState()),
        ChangeNotifierProvider<AppConfigService>.value(value: config),
        ChangeNotifierProvider(
          create: (_) => UpcomingStore(prefs, cancelNotification: (_) async {}),
        ),
        ChangeNotifierProvider<CampusReminderSetting>(
          create: (context) => CampusReminderSetting(
            prefs,
            upcoming: context.read<UpcomingStore>(),
          ),
        ),
        Provider<ModuleSession>(
          create: (_) =>
              createSession?.call() ??
              ModuleSession(
                idToken: ({bool forceRefresh = false}) async => 'token',
                currentUid: () => 'u1',
                signOut: () async {},
              ),
        ),
      ],
      child: MaterialApp(
        theme: NumerTheme.build(
          seed: Colors.indigo,
          brightness: Brightness.light,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => CampusScreen(
            modules: visibleModules(ModuleSection.campus, config, 'u1'),
            onOpen: (module) => openModule(context, module),
          ),
        ),
      ),
    ),
  );
}

Future<void> _openEvents(WidgetTester tester) async {
  await tester.tap(find.text('Events'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
  await tester.pumpAndSettle();
  // the placeholder waits a little before it shows
  await tester.pump(const Duration(milliseconds: 350));
}

void main() {
  testWidgets('events starts only after its campus row is tapped', (
    tester,
  ) async {
    final response = Completer<void>();
    final client = _EventsClient()..loadingEvents = response.future;
    var sessions = 0;
    var tokenCalls = 0;
    await _pumpCampus(
      tester,
      client,
      createSession: () {
        sessions++;
        return ModuleSession(
          idToken: ({bool forceRefresh = false}) async {
            tokenCalls++;
            return 'account-token';
          },
          currentUid: () => 'u1',
          signOut: () async {},
        );
      },
    );

    expect(find.text('Events'), findsOneWidget);
    expect(find.byType(EventsModuleBody), findsNothing);
    expect(sessions, 0);
    expect(tokenCalls, 0);
    expect(client.requests, isEmpty);

    await _openEvents(tester);
    final feature = tester.widget<EventsFeature>(find.byType(EventsFeature));
    expect(feature.baseUrl, _baseUrl);
    expect(feature.openLink, isNotNull);
    expect(feature.reminders, isNotNull);
    expect(client.requests.first.url.path, _sessionPath);
    expect(
      client.requests.first.headers['Authorization'],
      'Bearer account-token',
    );
    expect(sessions, 1);
    expect(tokenCalls, greaterThan(0));
    expect(find.byType(NumerSkeletonShape), findsOneWidget);

    response.complete();
    await tester.pumpAndSettle();
    expect(find.text('Nothing'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(EventsFeature), findsNothing);
  });

  testWidgets('events uses the role from the package session', (tester) async {
    await _pumpCampus(tester, _EventsClient(role: 'admin'));
    await _openEvents(tester);

    await tester.tap(find.byType(NumerTitleButton));
    await tester.pumpAndSettle();
    for (final label in [
      'Upcoming',
      'Past',
      'My events',
      'Requests',
      'Analytics',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('events shows a retry when the first list load fails', (
    tester,
  ) async {
    final client = _EventsClient()..offline = true;
    await _pumpCampus(tester, client);
    await _openEvents(tester);

    expect(find.text('Retry'), findsOneWidget);
    client.offline = false;
    await tester.ensureVisible(find.text('Retry'));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('the loaded list stays visible when a refresh fails', (
    tester,
  ) async {
    final client = _EventsClient(events: [_event]);
    await _pumpCampus(tester, client);
    await _openEvents(tester);
    expect(find.text('Open day'), findsOneWidget);

    client.offline = true;
    await expectLater(
      EventCache.instance.approved(force: true),
      throwsA(isA<NetworkException>()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Open day'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
