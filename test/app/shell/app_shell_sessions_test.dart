import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'shell_fakes.dart';

// a timer of one minute that started long ago
class _RunningTimer extends FakeShellState {
  DateTime? savedUntil;
  final start = DateTime.now().subtract(const Duration(minutes: 40));

  @override
  Map<String, bool> get timerRunning => {'math': savedUntil == null};

  @override
  Map<String, DateTime?> get timerStart => {'math': start};

  @override
  Map<String, bool> get pomodoroPaused => const {};

  @override
  String? get activeSessionKind => savedUntil == null ? 'timer' : null;

  @override
  String? get activeSessionCourseId => savedUntil == null ? 'math' : null;

  @override
  Duration currentElapsedTimer(String id) => DateTime.now().difference(start);

  @override
  Future<int> stopTimer(String id, {DateTime? forcedEnd}) async {
    savedUntil = forcedEnd;
    return 60;
  }
}

void main() {
  for (final (name, order, hidden) in [
    ('home first', <String>[], <String>[]),
    ('study first', ['study', 'home', 'groups', 'habits'], <String>[]),
    ('home hidden', ['study', 'groups', 'habits', 'home'], ['home']),
  ]) {
    testWidgets('a timer ends by itself with $name', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
        'tab_order_v1': order,
        'tab_hidden_v1': hidden,
        'timer_planned_math': 60,
      });
      final state = _RunningTimer();
      await pumpShell(
        tester,
        AppConfigService(
          prefs: await SharedPreferences.getInstance(),
          fetch: () async => null,
          build: 10,
        ),
        state: state,
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();

      expect(state.savedUntil, state.start.add(const Duration(minutes: 1)));
      expect(
        find.byType(AutoFinishWatcher, skipOffstage: false),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 10));
    });
  }
}
