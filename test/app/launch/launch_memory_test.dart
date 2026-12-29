import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/launch/launch_memory.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('the next launch expects a wait between the old and the new', () async {
    SharedPreferences.setMockInitialValues({});
    final memory = LaunchMemory(await SharedPreferences.getInstance());
    expect(memory.accent, isNull);
    expect(memory.expectedWait, 0.85);

    memory.keepWait(1.25);
    expect(memory.expectedWait, closeTo(1.05, 1e-9));
    memory.keepWait(60);
    expect(memory.expectedWait, closeTo(1.725, 1e-9));

    memory.keepAccent(Colors.teal);
    expect(memory.accent, Color(Colors.teal.toARGB32()));
  });
}
