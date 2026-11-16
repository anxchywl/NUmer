import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:muto_feature/muto_feature.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/app/modules/module_registry.dart';
import 'package:numer_app/app/modules/open_module.dart';
import 'package:numer_app/core/config/app_config.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/features/campus/campus.dart';
import 'package:numer_app/features/muto/muto.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/module_fakes.dart';

final _baseUrl = Uri.https('127.0.0.1');
const _sessionPath = '/api/v1/me';
const _listingsPath = '/api/v1/listings';
const _listing = {
  'id': 'listing-1',
  'version': 1,
  'kind': 'sale',
  'status': 'active',
  'title': 'Desk lamp',
  'description': 'Works well',
  'condition': 'good',
  'category': 'furniture',
  'images': [],
  'seller_id': 'seller-1',
  'seller_display_name': 'Seller',
  'created_at': '2026-01-02T03:04:05Z',
  'updated_at': '2026-01-03T03:04:05Z',
  'price': {'minor_units': 1200, 'currency': 'KZT'},
};

class _MutoClient extends http.BaseClient {
  final requests = <http.BaseRequest>[];
  List<Map<String, Object>> listings = const [];
  Future<void>? loadingListings;
  bool offline = false;
  bool verified = true;
  bool rejectFirstToken = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request);
    final path = request.url.path;
    if (rejectFirstToken &&
        request.headers['Authorization'] == 'Bearer token') {
      return _response({}, 401);
    }
    if (path == _listingsPath) {
      await loadingListings;
      if (offline) throw http.ClientException('offline');
    }
    return _response(switch (path) {
      _sessionPath => {
        'data': {
          'user_id': 'u1',
          'display_name': 'Student',
          'is_verified': verified,
          'is_admin': false,
        },
      },
      _listingsPath => {
        'data': listings,
        'meta': {'next_cursor': null},
      },
      '$_listingsPath/listing-1' => {'data': _listing},
      '/api/v1/me/listings' => {
        'data': [],
        'meta': {'next_cursor': null},
      },
      '/api/v1/favorites/ids' => {'data': []},
      _ => throw StateError('unexpected Muto request: $path'),
    });
  }

  http.StreamedResponse _response(Object body, [int status = 200]) =>
      http.StreamedResponse(
        Stream.value(utf8.encode(jsonEncode(body))),
        status,
      );
}

Future<void> _pumpCampus(
  WidgetTester tester, {
  ModuleSession Function()? createSession,
}) async {
  await tester.binding.setSurfaceSize(const Size(430, 920));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(
    'app_config_v1',
    AppConfig(
      minSupportedBuild: 0,
      modules: {
        'muto': ModuleFlag(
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
  addTearDown(config.dispose);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>(create: (_) => FakeAppState()),
        ChangeNotifierProvider<AppConfigService>.value(value: config),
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

Future<void> _openMarketplace(WidgetTester tester) async {
  await tester.tap(find.text('Marketplace'));
  await tester.pumpAndSettle();
}

void _testMarketplace(
  String description,
  Future<void> Function(WidgetTester tester, _MutoClient client) test,
) {
  testWidgets(description, (tester) async {
    final client = _MutoClient();
    await http.runWithClient(() => test(tester, client), () => client);
  });
}

void main() {
  _testMarketplace('muto starts only after its campus row is tapped', (
    tester,
    client,
  ) async {
    final response = Completer<void>();
    client.loadingListings = response.future;
    var sessions = 0;
    var tokenCalls = 0;
    await _pumpCampus(
      tester,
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

    expect(find.text('Buy and sell between students'), findsOneWidget);
    expect(find.byType(MutoFeature), findsNothing);
    expect(sessions, 0);
    expect(tokenCalls, 0);
    expect(client.requests, isEmpty);

    await _openMarketplace(tester);
    final feature = tester.widget<MutoFeature>(find.byType(MutoFeature));
    expect(feature.config.baseUri, _baseUrl);
    expect(feature.chrome, MutoChrome.host);
    expect(feature.beforeFirstListing, isNotNull);
    expect(sessions, 1);
    expect(tokenCalls, greaterThan(0));
    expect(client.requests.first.url.path, _sessionPath);
    expect(
      client.requests.first.headers['Authorization'],
      'Bearer account-token',
    );
    expect(tester.widgetList<Tab>(find.byType(Tab)).map((tab) => tab.text), [
      'Browse',
      'Favorites',
      'My listings',
    ]);
    expect(
      find.descendant(
        of: find.byType(ExcludeSemantics),
        matching: find.byType(ListView),
      ),
      findsOneWidget,
    );
    expect(find.text('Nothing here yet'), findsNothing);

    response.complete();
    await tester.pumpAndSettle();
    expect(find.text('Nothing here yet'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(MutoFeature), findsNothing);
  });

  _testMarketplace('muto retries a rejected request with the refreshed token', (
    tester,
    client,
  ) async {
    client.rejectFirstToken = true;
    var refreshes = 0;
    await _pumpCampus(
      tester,
      createSession: () => ModuleSession(
        idToken: ({bool forceRefresh = false}) async {
          if (forceRefresh) refreshes++;
          return refreshes == 0 ? 'token' : 'refreshed-token';
        },
        currentUid: () => 'u1',
        signOut: () async {},
      ),
    );

    await _openMarketplace(tester);

    expect(refreshes, 1);
    expect(
      client.requests
          .where((request) => request.url.path == _sessionPath)
          .map((request) => request.headers['Authorization']),
      ['Bearer token', 'Bearer refreshed-token'],
    );
    expect(find.text('Nothing here yet'), findsOneWidget);
  });

  _testMarketplace(
    'the menu displays the rules and only accepting lets users list',
    (tester, client) async {
      await _pumpCampus(tester);
      await _openMarketplace(tester);

      await tester.tap(find.byTooltip('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Community rules'));
      await tester.pumpAndSettle();
      expect(find.byType(CommunityRulesScreen), findsOneWidget);
      expect(find.text('Accept'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.text('My listings'));
      await tester.pumpAndSettle();
      final newListing = find.widgetWithText(
        FloatingActionButton,
        'New listing',
      );
      await tester.tap(newListing);
      await tester.pumpAndSettle();
      expect(find.text('Accept'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Basics'), findsNothing);

      await tester.tap(newListing);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Accept'));
      await tester.pumpAndSettle();
      expect(find.text('Basics'), findsOneWidget);
    },
  );

  _testMarketplace('muto retries the first load and retains listings offline', (
    tester,
    client,
  ) async {
    client.offline = true;
    client.listings = [_listing];
    await _pumpCampus(tester);
    await _openMarketplace(tester);

    expect(find.text('Could not load listings'), findsOneWidget);
    client.offline = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Desk lamp'), findsOneWidget);

    client.offline = true;
    await tester
        .widget<RefreshIndicator>(find.byType(RefreshIndicator))
        .onRefresh();
    await tester.pumpAndSettle();
    expect(find.text('Desk lamp'), findsOneWidget);
    expect(find.text('Could not load listings'), findsNothing);
  });

  _testMarketplace(
    'muto shows the verified email requirement in listing detail',
    (tester, client) async {
      client.verified = false;
      client.listings = [_listing];
      await _pumpCampus(tester);
      await _openMarketplace(tester);
      await tester.tap(find.text('Desk lamp'));
      await tester.pumpAndSettle();

      expect(find.text('Telegram'), findsNothing);
      expect(
        find.text(
          'Contact details are shown only to accounts with a verified '
          '@nu.edu.kz email.',
        ),
        findsOneWidget,
      );
    },
  );
}
