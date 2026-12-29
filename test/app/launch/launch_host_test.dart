import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_theme.dart';
import 'package:numer_app/app/launch/launch_controller.dart';
import 'package:numer_app/app/launch/launch_host.dart';
import 'package:numer_app/app/launch/launch_painter.dart';
import 'package:numer_app/app/launch/launch_scope.dart';
import 'package:numer_app/app/launch/launch_timeline.dart';
import 'package:numer_app/shared/launch/entrance.dart';
import 'package:numer_app/shared/launch/entrance_reveal.dart';
import 'package:numer_app/app/launch/loading_screen.dart';

const _frame = Duration(milliseconds: 16);
const _label = 'Loading your profile';

final _picture = find.byWidgetPredicate(
  (widget) => widget is CustomPaint && widget.painter is LaunchPainter,
);

final _letter = find.descendant(
  of: find.byType(LoadingScreen),
  matching: find.byType(Center),
);

ThemeData _theme(Brightness brightness) =>
    buildAppTheme(Colors.indigo, brightness);

// a page inside its own app, as both loaders are
Widget _app(LaunchView view, Widget page, {Key? key}) => MaterialApp(
  key: key,
  theme: _theme(Brightness.light),
  home: LaunchMarker(view: view, child: page),
);

final _loader = Builder(
  builder: (context) => LoadingScreen(
    message: _label,
    quiet: LaunchScope.stageOf(context).hidesPage,
  ),
);

void main() {
  late ValueNotifier<Widget> page;
  setUp(
    () => page = ValueNotifier(
      _app(LaunchView.loading, _loader, key: const ValueKey('bootstrap')),
    ),
  );
  tearDown(() => page.dispose());

  Future<LaunchController> pump(
    WidgetTester tester, {
    bool reduceMotion = false,
    Brightness brightness = Brightness.light,
    Size size = const Size(390, 844),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(size: size, disableAnimations: reduceMotion),
        child: LaunchHost(
          splash: brightness == Brightness.light
              ? Colors.white
              : const Color(0xFF121212),
          scheme: _theme(brightness).colorScheme,
          child: ValueListenableBuilder(
            valueListenable: page,
            builder: (_, child, _) => child,
          ),
        ),
      ),
    );
    return LaunchScope.read(tester.element(find.byType(MaterialApp)))!;
  }

  Future<Duration> until(WidgetTester tester, bool Function() done) async {
    var waited = Duration.zero;
    while (!done()) {
      await tester.pump(_frame);
      waited += _frame;
      if (waited > const Duration(seconds: 30)) fail('never happened');
    }
    return waited;
  }

  void showHome({Widget child = const Text('home')}) =>
      page.value = _app(LaunchView.home, child, key: const ValueKey('app'));

  testWidgets('one picture runs through both loaders and ends at home', (
    tester,
  ) async {
    final launch = await pump(tester);
    await until(tester, () => launch.t > 0.45);
    final before = launch.t;

    page.value = _app(LaunchView.loading, _loader, key: const ValueKey('gate'));
    await tester.pump(_frame);
    expect(launch.t, greaterThanOrEqualTo(before));
    expect(launch.veil, 1);
    expect(_picture, findsOneWidget);

    showHome();
    final wait = await until(
      tester,
      () => launch.entrance.value.phase == EntrancePhase.playing,
    );
    expect(wait, lessThan(const Duration(milliseconds: 800)));
    await until(tester, () => launch.isOver);
    await tester.pump();
    expect(_picture, findsNothing);
    expect(launch.entrance.takeFirstRun(), isFalse);
  });

  testWidgets('home that is ready at once appears after about 0.75 s', (
    tester,
  ) async {
    showHome();
    final launch = await pump(tester);
    final wait = await until(
      tester,
      () => launch.stage.value == LaunchStage.leaving,
    );
    expect(wait.inMilliseconds, inInclusiveRange(700, 800));
  });

  testWidgets('the water is still full in the first frame of the leaving', (
    tester,
  ) async {
    showHome(child: const EntranceReveal.header(child: Text('home')));
    final launch = await pump(tester);
    await until(tester, () => launch.isLeaving);
    expect(launch.drainTime, 0);
    expect(launch.veil, 0);
    final paint = tester.widget<CustomPaint>(_picture);
    expect(
      (Canvas canvas) => paint.painter!.paint(canvas, const Size(390, 844)),
      isNot(paintsNothing),
    );
    await until(tester, () => launch.isOver);
  });

  testWidgets('late home takes over mid-breath without resetting the mark', (
    tester,
  ) async {
    final launch = await pump(tester);
    await until(tester, () => launch.breath > 0.8);
    var taps = 0;
    showHome(
      child: EntranceReveal.header(
        child: TextButton(onPressed: () => taps++, child: const Text('home')),
      ),
    );
    await tester.pump(_frame);
    final before = launch.breath;
    await tester.pump(_frame);
    expect(launch.stage.value, LaunchStage.leaving);
    expect(launch.breath, closeTo(before, 0.02));
    await tester.pump(const Duration(milliseconds: 300));
    expect(launch.drainTime, closeTo(0.3, 0.001));
    await tester.tap(find.text('home'));
    expect(taps, 1);
    await until(tester, () => launch.isOver);
  });

  testWidgets('another screen waits for the whole tide, then takes touches', (
    tester,
  ) async {
    final launch = await pump(tester);
    await until(tester, () => launch.t > 0.45);
    var taps = 0;
    page.value = _app(
      LaunchView.screen,
      TextButton(onPressed: () => taps++, child: const Text('sign in')),
      key: const ValueKey('app'),
    );
    await until(tester, () => launch.stage.value == LaunchStage.leaving);
    expect(launch.t, homeAt);
    await tester.pump(_frame);
    await tester.tap(find.text('sign in'));
    expect(taps, 1);

    await tester.pump(const Duration(milliseconds: 200));
    expect(launch.drainTime, greaterThan(0.2));
    await until(tester, () => launch.isOver);
    await tester.pump();
    expect(_picture, findsNothing);
  });

  // as a notification that launched the app does
  testWidgets('a page opened over home comes in below the leaving water', (
    tester,
  ) async {
    showHome(child: const EntranceReveal.tile(order: 0, child: Text('home')));
    final launch = await pump(tester);
    await until(tester, () => launch.t > 0);
    Navigator.of(tester.element(find.text('home'))).push(
      PageRouteBuilder<void>(pageBuilder: (_, _, _) => const Text('piano')),
    );
    await tester.pump(_frame);

    await until(tester, () => launch.stage.value == LaunchStage.leaving);
    expect(launch.t, homeAt);
    await until(tester, () => launch.isOver);
    await tester.pump();
    expect(_picture, findsNothing);
    expect(launch.entrance.value.phase, EntrancePhase.done);
  });

  testWidgets('touches never reach a page that cannot be seen', (tester) async {
    var taps = 0;
    showHome(
      child: TextButton(onPressed: () => taps++, child: const Text('home')),
    );
    await pump(tester);
    await tester.pump(_frame);
    await tester.tap(find.text('home'), warnIfMissed: false);
    expect(taps, 0);
  });

  testWidgets('reduce motion fades from the splash colour without a tide', (
    tester,
  ) async {
    showHome();
    final launch = await pump(tester, reduceMotion: true);
    await until(tester, () => launch.stage.value == LaunchStage.leaving);
    expect(launch.t, 0);
    final fade = await until(tester, () => launch.isOver);
    expect(fade, lessThan(const Duration(milliseconds: 300)));
  });

  testWidgets('reduce motion shows the letter when the wait is long', (
    tester,
  ) async {
    final launch = await pump(tester, reduceMotion: true);
    expect(_letter, findsNothing);
    await until(tester, () => launch.isOver);
    await tester.pump();
    expect(_letter, findsOneWidget);
  });

  testWidgets('a screen reader finds one loading label', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.bySemanticsLabel(_label), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the first run plays longer and is taken once', (tester) async {
    page.value = _app(LaunchView.screen, const Text('setup'));
    final launch = await pump(tester);
    await until(tester, () => launch.isOver);

    launch.startFirstRun(reduceMotion: false);
    var isFinished = false;
    launch.finished.then((_) => isFinished = true);
    await until(tester, () => launch.stage.value == LaunchStage.covered);
    showHome();
    await tester.pump(const Duration(milliseconds: 300));
    expect(launch.entrance.takeFirstRun(), isFalse);
    expect(isFinished, isFalse);

    final wait = await until(tester, () => launch.isOver);
    await tester.pump();
    expect(wait, lessThan(const Duration(milliseconds: 3600)));
    expect(isFinished, isTrue);
    expect(launch.entrance.takeFirstRun(), isTrue);
    expect(launch.entrance.takeFirstRun(), isFalse);
  });

  for (final brightness in Brightness.values) {
    testWidgets('the first frame is the ${brightness.name} splash colour', (
      tester,
    ) async {
      await pump(tester, brightness: brightness);
      final box = tester.renderObject<RenderCustomPaint>(_picture);
      expect(
        box,
        paints..rect(
          color: brightness == Brightness.light
              ? const Color(0xFFFFFFFF)
              : const Color(0xFF121212),
        ),
      );
    });
  }

  testWidgets('a small and a wide screen play to the end', (tester) async {
    for (final size in [const Size(320, 568), const Size(1024, 768)]) {
      final launch = await pump(tester, size: size);
      await until(tester, () => launch.t > 0.45);
      showHome();
      await until(tester, () => launch.isOver);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      page.value = _app(LaunchView.loading, _loader);
    }
  });
}
