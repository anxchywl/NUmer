import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/widgets/settings/settings_switches_section.dart';

import 'settings_fakes.dart';

const _section = Scaffold(body: SettingsSwitchesSection());

void main() {
  const descriptions = {
    'en': 'Ask for a note after each session',
    'ru': 'Предлагать заметку после каждой сессии',
    'kk': 'Әр сессиядан кейін жазба ұсыну',
  };
  for (final entry in descriptions.entries) {
    testWidgets('quick notes describes the setting in ${entry.key}', (
      tester,
    ) async {
      await pumpSettings(tester, _section, language: entry.key);

      expect(find.text(entry.value), findsOneWidget);
    });
  }

  testWidgets('the row turns quick notes off', (tester) async {
    final state = await pumpSettings(tester, _section);

    await tester.tap(find.text('Quick notes'));
    await tester.pump();

    expect(state.notes, [false]);
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);
  });

  testWidgets('the switches keep the theme colours', (tester) async {
    await pumpSettings(tester, _section);

    for (final control in tester.widgetList<Switch>(find.byType(Switch))) {
      expect(control.activeThumbColor, isNull);
      expect(control.activeTrackColor, isNull);
    }
  });
}
