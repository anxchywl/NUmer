import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/account/monster/monster_avatar.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_fakes.dart';

void main() {
  testWidgets('a moving character stands still once it is off', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final motion = AvatarMotion(prefs);
    await tester.pumpWidget(
      ChangeNotifierProvider<AvatarMotion>.value(
        value: motion,
        child: MaterialApp(
          theme: NumerTheme.build(
            seed: Colors.indigo,
            brightness: Brightness.light,
          ),
          home: const MonsterView(number: 7, size: 100, isLive: true),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isTrue);

    await motion.set(false);
    await tester.pumpAndSettle();
    expect(AvatarMotion(prefs).isOn, isFalse);

    await motion.set(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('appearance has the switch', (tester) async {
    await pumpSettings(tester, const SettingsScreen());
    await tester.tap(find.text('Appearance'));
    await tester.pumpAndSettle();
    Switch shown() => tester.widget(find.byType(Switch).last);
    expect(shown().value, isTrue);
    await tester.tap(find.text('Avatar animations'));
    await tester.pumpAndSettle();
    expect(shown().value, isFalse);
  });
}
