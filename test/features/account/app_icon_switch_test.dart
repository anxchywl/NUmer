import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/account.dart';

import 'settings_fakes.dart';

void main() {
  testWidgets(
    'the icon follows once, after appearance is left',
    (tester) async {
      final worn = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('numer/app_icon'),
        (call) async {
          worn.add(call.arguments);
          return null;
        },
      );
      await pumpSettings(tester, const SettingsScreen());
      await tester.tap(find.text('Appearance'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Icon in the accent color'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Emerald'));
      await tester.pumpAndSettle();
      expect(worn, isEmpty);

      await tester.pumpWidget(const SizedBox());
      expect(worn, ['icon_10b981']);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
