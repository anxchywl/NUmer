import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/feedback/touch_feedback.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  test('each switch silences its own half and is remembered', () async {
    SharedPreferences.setMockInitialValues({});
    final messenger = binding.defaultBinaryMessenger;
    const channel = MethodChannel('numer/touch_sounds');
    final log = <String>[];
    messenger
      ..setMockMethodCallHandler(channel, (call) async {
        log.add('sound ${call.arguments}');
        return null;
      })
      ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'HapticFeedback.vibrate') log.add('vibration');
        return null;
      });
    addTearDown(() {
      NumerFeedback.player = NumerFeedback.vibrate;
      messenger
        ..setMockMethodCallHandler(channel, null)
        ..setMockMethodCallHandler(SystemChannels.platform, null);
    });
    Future<List<String>> tap() async {
      log.clear();
      NumerFeedback.play(NumerTouch.tap);
      await pumpEventQueue();
      return [...log];
    }

    final prefs = await SharedPreferences.getInstance();
    final touch = TouchFeedback(prefs);
    expect(await tap(), ['vibration', 'sound tap']);
    await touch.setSounds(false);
    expect(await tap(), ['vibration']);
    await touch.setVibration(false);
    expect(await tap(), isEmpty);
    final next = TouchFeedback(prefs);
    expect((next.hasSounds, next.hasVibration), (false, false));
  });

  test('every touch has its sound', () {
    for (final touch in NumerTouch.values) {
      expect(File('assets/sounds/${touch.name}.wav').existsSync(), isTrue);
    }
  });
}
