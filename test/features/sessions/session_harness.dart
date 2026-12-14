import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/entities/entities.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../time_zones/session_storage.dart';
import '../home/home_fakes.dart';

const keyboardHeight = 336.0;
const screenHeight = 844.0;

// the real state on real storage, so a test sees what is saved
void useSessions() {
  setUpAll(() {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dexterous.com/flutter/local_notifications'),
          (call) async => call.method == 'initialize' ? true : null,
        );
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));
  useSessionStorage();
}

List<LocalSession> get savedSessions =>
    LocalDatabase.instance.sessions().toList();

// midnight cuts a session in two, and the second part starts right on it
List<LocalSession> get savedRuns => savedSessions.where((session) {
  final start = DateTime.fromMillisecondsSinceEpoch(session.startUtcMs);
  return start != DateUtils.dateOnly(start);
}).toList();

void sessionTest(
  String name,
  Future<void> Function(WidgetTester tester, SessionHarness h) body,
) => testWidgets(name, (tester) async {
  final harness = SessionHarness(tester);
  await harness.load();
  try {
    await body(tester, harness);
  } finally {
    // left open, the storage would hang the tests after a failed one
    await harness.close();
  }
});

class SessionHarness {
  SessionHarness(this.tester);

  final WidgetTester tester;
  late AppState state;

  Future<void> load() => tester.runAsync(() async {
    await Storage.saveCourses([
      course('math', 'Calculus II (MATH 162)'),
      course('phys', 'General Physics'),
    ]);
    state = AppState();
    await state.load();
  });

  Future<void> pump(
    Widget body, {
    Locale locale = const Locale('en'),
    Brightness brightness = Brightness.light,
    double textScale = 1,
    double width = 390,
    bool reduceMotion = false,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, screenHeight);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: NumerTheme.build(
            seed: const Color.fromARGB(255, 68, 138, 255),
            brightness: brightness,
          ).copyWith(platform: TargetPlatform.android),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: reduceMotion,
            ),
            child: child!,
          ),
          home: Scaffold(body: body),
        ),
      ),
    );
    await settle();
  }

  AppLocalizations get l10n =>
      AppLocalizations.of(tester.element(find.byType(Scaffold).first))!;

  Future<void> settle() => _flush(const Duration(milliseconds: 40));

  // one tick of the pomodoro, whose saving takes less than the next second
  Future<void> tick() async {
    await tester.pump(const Duration(seconds: 1));
    await _flush(Duration.zero);
    await tester.pump(const Duration(milliseconds: 600));
  }

  // storage answers in real time, the widgets move in fake time
  Future<void> _flush(Duration step) async {
    for (var turn = 0; turn < 30; turn++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(step);
    }
  }

  Future<void> tap(Finder finder) async {
    await tester.tap(finder);
    await tester.pump();
    await settle();
  }

  Future<void> close() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
    state.dispose();
    // closed here, what the test wrote ends only in its own zone
    var isClosed = false;
    final closing = Storage.closeForSignOut().whenComplete(
      () => isClosed = true,
    );
    // a busy machine needs more than one round for the last writes
    while (!isClosed) {
      await settle();
    }
    await closing;
  }
}

Duration minutes(int count) => Duration(minutes: count);

DateTime ago(Duration time) => DateTime.now().subtract(time);
