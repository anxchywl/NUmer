import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/app/modules/module_registry.dart';
import 'package:numer_app/app/modules/open_module.dart';
import 'package:numer_app/core/config/app_config.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/identity/id_token_provider.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/core/observability/crash_reporter.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/campus/campus.dart';
import 'package:numer_app/features/clavis/clavis.dart';
import 'package:numer_app/features/clavis/clavis_module_body.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:piano_room_feature/piano_room_feature.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../support/module_fakes.dart';
import 'clavis_fakes.dart';

Future<AppConfigService> _config(SharedPreferences prefs) async {
  await prefs.setString(
    'app_config_v1',
    AppConfig(
      minSupportedBuild: 0,
      modules: {
        'clavis': ModuleFlag(
          enabled: true,
          rollout: 0,
          allow: const ['u1'],
          minBuild: 0,
          baseUrl: Uri.parse('https://clavis.test'),
        ),
      },
    ).toJson(),
  );
  return AppConfigService(prefs: prefs, fetch: () async => null, build: 1);
}

// the registered descriptor, with the sample data in place of the backend
final _sampled = ModuleDescriptor(
  id: clavisModule.id,
  title: clavisModule.title,
  subtitle: clavisModule.subtitle,
  icon: clavisModule.icon,
  section: clavisModule.section,
  flagId: clavisModule.flagId,
  needsBaseUrl: clavisModule.needsBaseUrl,
  builder: (_) => NumerModuleScaffold.bare(
    title: 'Piano room',
    body: ClavisModuleBody(remoteBuilder: (_, _, _) => SampleRemote()),
  ),
);

Future<UpcomingStore> _pumpBody(
  WidgetTester tester,
  ClavisRemoteBuilder remoteBuilder,
) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final config = await _config(prefs);
  final store = UpcomingStore(prefs, cancelNotification: (_) async {});
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthController>(
          create: (_) => FakeAuthController(),
        ),
        Provider<CrashReporter>(create: (_) => NoopCrashReporter()),
        ChangeNotifierProvider<AppConfigService>.value(value: config),
        ChangeNotifierProvider<UpcomingStore>.value(value: store),
        ChangeNotifierProvider<CampusReminderSetting>(
          create: (_) => CampusReminderSetting(prefs, upcoming: store),
        ),
        Provider<ModuleSession>(
          create: (_) => ModuleSession(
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
        home: Scaffold(body: ClavisModuleBody(remoteBuilder: remoteBuilder)),
      ),
    ),
  );
  await tester.pumpAndSettle();
  // the sample answers after a delay
  await tester.pump(const Duration(seconds: 1));
  return store;
}

void main() {
  testWidgets('the piano room starts only when its row is opened', (
    tester,
  ) async {
    var tokenCalls = 0;
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final config = await _config(prefs);
    final session = ModuleSession(
      idToken: ({bool forceRefresh = false}) async {
        tokenCalls++;
        return 'token';
      },
      currentUid: () => 'u1',
      signOut: () async {},
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AppState>(create: (_) => FakeAppState()),
          ChangeNotifierProvider<AuthController>(
            create: (_) => FakeAuthController(),
          ),
          Provider<CrashReporter>(create: (_) => NoopCrashReporter()),
          ChangeNotifierProvider<AppConfigService>.value(value: config),
          ChangeNotifierProvider<UpcomingStore>(
            create: (_) =>
                UpcomingStore(prefs, cancelNotification: (_) async {}),
          ),
          ChangeNotifierProvider<CampusReminderSetting>(
            create: (context) => CampusReminderSetting(
              prefs,
              upcoming: context.read<UpcomingStore>(),
            ),
          ),
          Provider<ModuleSession>.value(value: session),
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
              modules: visibleModules(
                ModuleSection.campus,
                config,
                'u1',
                registry: [_sampled],
              ),
              onOpen: (d) => openModule(context, d),
            ),
          ),
        ),
      ),
    );

    expect(tokenCalls, 0);
    expect(find.byType(ClavisModuleBody), findsNothing);

    await tester.tap(find.text('Piano room'));
    await tester.pumpAndSettle();

    expect(find.byType(ClavisModuleBody), findsOneWidget);
    expect(find.byType(PianoRoomFeature), findsOneWidget);
    // the scaffold brings no header of its own
    expect(find.text('Piano room'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byType(ClavisModuleBody), findsNothing);
    expect(tokenCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bookings made in the module reach upcoming', (tester) async {
    final builtFor = <(Uri, String)>[];
    // by the server clock the reminder time has passed, so none is scheduled
    final start = DateTime.now().add(const Duration(hours: 2));
    final remote = SampleRemote(
      clock: () => start.subtract(const Duration(minutes: 20)),
    );
    final store = await _pumpBody(tester, (baseUri, uid, _) {
      builtFor.add((baseUri, uid));
      return remote;
    });

    expect(builtFor, [(Uri.parse('https://clavis.test'), 'u1')]);
    final feature = tester.widget<PianoRoomFeature>(
      find.byType(PianoRoomFeature),
    );
    final booking = PianoRoomBooking(
      id: 'b1',
      slotId: 's1',
      studentId: 'u1',
      start: start,
      end: start.add(const Duration(hours: 1)),
    );
    feature.onBooked!(booking);
    await tester.pump();

    expect(store.upcoming('u1').single.title, 'Piano room');

    // the server no longer has it, as after a release whose answer got lost
    feature.onWeekLoaded!(
      remote.policy.schedule(
        monday: remote.policy.mondayOf(start),
        now: remote.now(),
        studentId: 'u1',
        bookings: const [],
        effectiveLimit: 2,
      ),
    );
    await tester.pump();
    expect(store.upcoming('u1'), isEmpty);

    feature.onBooked!(booking);
    await tester.pump();
    expect(store.upcoming('u1'), hasLength(1));

    // the module is gone, the callback of a request still running is delivered
    await tester.pumpWidget(const SizedBox());
    feature.onReleased!('b1');
    await tester.pump();

    expect(store.upcoming('u1'), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opening the module keeps the device time zone', (tester) async {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Berlin'));

    // the sample reloads the zone database, as the remote does
    await _pumpBody(tester, (_, _, _) => SampleRemote());

    expect(tz.local.name, 'Europe/Berlin');
  });

  testWidgets('a silent clock holds the week up for five seconds only', (
    tester,
  ) async {
    final never = Completer<void>();
    final pumping = _pumpBody(
      tester,
      (_, _, _) => SampleRemote(clockGate: never.future),
    );
    await pumping;
    expect(find.byType(PianoRoomFeature), findsNothing);

    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(find.byType(PianoRoomFeature), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a signed out clock sync still mounts the module', (
    tester,
  ) async {
    await _pumpBody(
      tester,
      (_, _, _) => SampleRemote(clockFailure: const SignedOutException()),
    );

    expect(find.byType(PianoRoomFeature), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the room keeps its page while the clock is on its way', (
    tester,
  ) async {
    final gate = Completer<void>();
    await _pumpBody(tester, (_, _, _) => SampleRemote(clockGate: gate.future));
    expect(find.byType(PianoRoomWaiting), findsOneWidget);
    final hour = tester.getRect(find.text('09:00'));
    gate.complete();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(PianoRoomWaiting), findsNothing);
    expect(tester.getRect(find.text('09:00')), hour);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
