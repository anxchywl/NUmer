import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/app_icon/app_icon.dart';
import 'package:numer_app/core/app_icon/icon_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _channel = MethodChannel('numer/app_icon');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Object?> worn;

  Future<AppIcon> icon({required bool isOn}) async {
    SharedPreferences.setMockInitialValues({});
    worn = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          worn.add(call.arguments);
          return null;
        });
    final icon = AppIcon(await SharedPreferences.getInstance());
    if (isOn) await icon.set(true);
    addTearDown(icon.dispose);
    return icon;
  }

  test('a listed colour is its own icon', () {
    for (final value in iconColors) {
      expect(nearestIconColor(Color(value)), value);
    }
  });

  test('any colour of the palette finds a close icon', () {
    for (var hue = 0; hue < 360; hue += 5) {
      final color = HSVColor.fromAHSV(1, hue.toDouble(), 0.8, 0.9).toColor();
      final icon = HSVColor.fromColor(Color(nearestIconColor(color)));
      final apart = (icon.hue - hue).abs();
      expect(apart > 180 ? 360 - apart : apart, lessThan(20), reason: '$hue');
    }
  });

  test('ios wears the nearest colour at once', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await (await icon(isOn: true)).follow(const Color(0xFF10B980));
    expect(worn, ['icon_10b981']);
  });

  test('switched off it goes back to the usual icon', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await (await icon(isOn: false)).follow(const Color(0xFF10B981));
    expect(worn, [iconNameOf(iconColors.first)]);
  });

  testWidgets('android waits until the app is out of sight', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final changed = await icon(isOn: true);
    await changed.follow(const Color(0xFF10B981));
    await changed.follow(const Color(0xFFFACC15));
    expect(worn, isEmpty);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    expect(worn, ['icon_facc15']);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    debugDefaultTargetPlatformOverride = null;
  });

  test('both phones have a drawn icon for every colour', () {
    const res = 'android/app/src/main/res';
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    for (final name in iconColors.skip(1).map(iconNameOf)) {
      expect(manifest, contains('android:name=".$name"'));
      expect(File('$res/mipmap-anydpi-v26/$name.xml').existsSync(), isTrue);
      expect(
        File(
          'ios/Runner/Assets.xcassets/$name.appiconset/icon.png',
        ).existsSync(),
        isTrue,
      );
    }
  });
}
