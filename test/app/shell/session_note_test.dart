import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/sessions/session_harness.dart';
import 'shell_fakes.dart';

void main() {
  useSessions();

  // the real state, so nothing but its own notifications reaches the shell
  sessionTest('the note opens once after a session ends', (tester, h) async {
    final prefs = await SharedPreferences.getInstance();
    final config = AppConfigService(
      prefs: prefs,
      fetch: () async => {},
      build: 10,
    );
    await pumpShell(tester, config, state: h.state);
    await h.settle();

    h.state.startTimer('math');
    h.state.timerStart['math'] = ago(minutes(5));
    await h.settle();
    h.state.stopTimer('math').ignore();
    await h.settle();
    expect(find.byType(ReflectionBottomSheet).hitTestable(), findsOneWidget);

    Navigator.of(tester.element(find.byType(ReflectionBottomSheet))).pop();
    await h.settle();
    expect(find.byType(ReflectionBottomSheet), findsNothing);
    expect(h.state.pendingReflections, isEmpty);
  });
}
