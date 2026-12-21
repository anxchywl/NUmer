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

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    worn = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          worn.add(call.arguments);
          return null;
        });
  });

  Future<AppIcon> icon({required bool isOn}) async {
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

  testWidgets(
    'android repairs a missed change without opening settings',
    (tester) async {
      final previous = AppIcon(await SharedPreferences.getInstance());
      await previous.set(true);
      await previous.follow(const Color(0xFF10B981));
      previous.dispose();
      final restarted = AppIcon(await SharedPreferences.getInstance());
      addTearDown(restarted.dispose);
      Color? loaded;
      restarted.reconcileOnHide(() => loaded);
      expect(worn, isEmpty);

      void hide() {
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
      }

      hide();
      expect(worn, isEmpty);
      loaded = const Color(0xFF10B981);
      hide();
      await tester.pump();
      hide();
      expect(worn, ['icon_10b981']);
      await restarted.set(false);
      expect(worn, hasLength(1));
      hide();
      expect(worn.last, iconNameOf(iconColors.first));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'startup never prompts for a new icon on ios',
    (tester) async {
      final changed = await icon(isOn: true);
      changed.reconcileOnHide(() => const Color(0xFF10B981));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      expect(worn, isEmpty);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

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
