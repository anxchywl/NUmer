import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/modules/open_module.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/events/events.dart';
import 'package:numer_app/features/events/events_module_body.dart';
import 'package:numer_app/features/news/news.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Routes extends NavigatorObserver {
  final names = <String?>[];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    names.add(route.settings.name);
  }
}

FeedItem _item({
  String id = 'event_campus_open_day',
  FeedKind kind = FeedKind.event,
}) => FeedItem(
  id: id,
  kind: kind,
  title: const {'en': 'Open day'},
  publishedAt: DateTime.utc(2026),
);

void main() {
  for (final (name, item, visible, opened)
      in <(String, FeedItem, List<ModuleDescriptor>, bool)>[
        (
          'opens a visible event on the root navigator',
          _item(),
          [eventsModule],
          true,
        ),
        ('declines when events is hidden', _item(), [], false),
        (
          'declines an announcement',
          _item(kind: FeedKind.announcement),
          [eventsModule],
          false,
        ),
        (
          'declines a missing token',
          _item(id: 'event_'),
          [eventsModule],
          false,
        ),
      ]) {
    testWidgets(name, (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final root = _Routes();
      late BuildContext feedContext;
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<ModuleSession>(
              create: (_) => ModuleSession(
                idToken: ({bool forceRefresh = false}) async =>
                    throw StateError('no account'),
                currentUid: () => null,
                signOut: () async {},
              ),
            ),
            ChangeNotifierProvider(
              create: (_) => AppConfigService(
                prefs: prefs,
                fetch: () async => null,
                build: 1,
              ),
            ),
            ChangeNotifierProvider(
              create: (_) =>
                  UpcomingStore(prefs, cancelNotification: (_) async {}),
            ),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            navigatorObservers: [root],
            home: Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (context) {
                  feedContext = context;
                  return const SizedBox();
                },
              ),
            ),
          ),
        ),
      );

      expect(
        openEventFromFeed(
          item,
          visible,
          open: (events, token) =>
              openModule(feedContext, events, eventToken: token),
        ),
        opened,
      );
      await tester.pumpAndSettle();

      if (opened) {
        expect(root.names.last, '/module/events');
        final body = tester.widget<EventsModuleBody>(
          find.byType(EventsModuleBody),
        );
        expect(body.initialEventToken, 'campus_open_day');
      } else {
        expect(root.names, ['/']);
        expect(find.byType(EventsModuleBody), findsNothing);
      }
    });
  }
}
