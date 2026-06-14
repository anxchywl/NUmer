import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/account/widgets/settings/settings_display_section.dart';
import 'package:numer_ui/numer_ui.dart';

import 'settings_fakes.dart';

const _section = Scaffold(
  body: SingleChildScrollView(child: SettingsDisplaySection()),
);

void main() {
  const values = {
    'en': ['Today', 'Off', 'Day goal', 'Week goal'],
    'ru': ['Сегодня', 'Выкл', 'За день', 'За неделю'],
    'kk': ['Бүгін', 'Өшірулі', 'Күндік', 'Апталық'],
  };
  for (final entry in values.entries) {
    testWidgets('values are in sentence case in ${entry.key}', (tester) async {
      await pumpSettings(tester, _section, language: entry.key);

      for (final value in entry.value) {
        expect(find.text(value), findsOneWidget);
      }
    });
  }

  testWidgets('no swipe hint is shown', (tester) async {
    await pumpSettings(tester, _section);

    expect(find.textContaining('swipe'), findsNothing);
  });

  testWidgets('the period row opens a list and saves the pick', (tester) async {
    final state = await pumpSettings(tester, _section);

    await tester.tap(find.text('Period'));
    await tester.pumpAndSettle();

    for (final label in ['This week', 'This month', 'This year', 'All time']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(
      find.descendant(
        of: find.widgetWithText(NumerRow, 'Today').last,
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('This month'));
    await tester.pumpAndSettle();

    expect(state.ranges, [HomeSummaryRange.month]);
    expect(find.text('This month'), findsOneWidget);
    expect(find.text('All time'), findsNothing);
  });

  testWidgets('a segment changes the progress bar', (tester) async {
    final state = await pumpSettings(tester, _section);

    await tester.tap(find.text('Day goal'));
    await tester.pumpAndSettle();

    expect(state.views, [ProgressView.day]);
  });
}
