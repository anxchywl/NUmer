import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'settings_fakes.dart';

const _statusBar = 47.0;
const _wholePage = Size(390, 4000);

void main() {
  setUp(
    () => PackageInfo.setMockInitialValues(
      appName: 'Numer',
      packageName: 'numer',
      version: '2.0.0',
      buildNumber: '20',
      buildSignature: '',
    ),
  );

  testWidgets('the app bar stays and the content scrolls under it', (
    tester,
  ) async {
    await pumpSettings(
      tester,
      const SettingsScreen(),
      padding: const EdgeInsets.only(top: _statusBar),
    );
    final title = find.text('Account & settings');
    final before = tester.getTopLeft(title);

    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(title), before);
    expect(before.dy, greaterThanOrEqualTo(_statusBar));
    expect(
      tester.getTopLeft(find.byType(ListView).first).dy,
      tester.getBottomLeft(find.byType(AppBar)).dy,
    );
  });

  testWidgets('every heading takes the section title style', (tester) async {
    await pumpSettings(tester, const SettingsScreen(), size: _wholePage);
    final expected = tester
        .element(find.byType(ListView).first)
        .text
        .sectionTitle;

    for (final heading in [
      'Profile',
      'Appearance',
      'Language',
      'Week starts on',
      'Study time per course',
      'Progress bar',
      'Notifications',
      'About',
    ]) {
      final style = tester.widget<Text>(find.text(heading)).style!;
      expect(style.color, expected.color, reason: heading);
      expect(style.fontSize, expected.fontSize, reason: heading);
      expect(style.fontWeight, expected.fontWeight, reason: heading);
    }
  });

  testWidgets('every group is one block at the screen padding', (tester) async {
    await pumpSettings(tester, const SettingsScreen(), size: _wholePage);
    final surfaces = find.descendant(
      of: find.byType(NumerBlock),
      matching: find.byWidgetPredicate(
        (widget) => widget is Material && widget.clipBehavior == Clip.antiAlias,
      ),
    );

    expect(find.byType(Card), findsNothing);
    expect(surfaces, findsNWidgets(7));
    for (var i = 0; i < 7; i++) {
      expect(tester.getTopLeft(surfaces.at(i)).dx, NumerSpace.lg);
      expect(tester.getSize(surfaces.at(i)).width, 390 - NumerSpace.lg * 2);
    }
  });

  testWidgets('the name appears once, beside the chosen avatar', (
    tester,
  ) async {
    await pumpSettings(tester, const SettingsScreen(), size: _wholePage);

    // the second match is the editable name field
    expect(
      find.descendant(
        of: find.byType(NumerRow),
        matching: find.text('Aru Bek'),
      ),
      findsOneWidget,
    );
    expect(find.widgetWithText(TextFormField, 'Aru Bek'), findsOneWidget);
    expect(find.text('Aru Bek'), findsNWidgets(2));
    expect(find.text('Add a personal goal'), findsNothing);
    expect(
      tester.widget<UniversalAvatar>(find.byType(UniversalAvatar)).avatarIndex,
      0,
    );
    expect(find.byType(FilledButton), findsOneWidget);
  });

  for (final language in ['en', 'ru', 'kk']) {
    testWidgets('the page lays out in $language at large text', (tester) async {
      await pumpSettings(
        tester,
        const SettingsScreen(),
        language: language,
        size: _wholePage,
        textScale: 1.3,
      );

      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a long title fits the app bar at large text', (tester) async {
    await pumpSettings(
      tester,
      const SettingsScreen(),
      language: 'kk',
      textScale: 1.3,
    );
    final title = find.text('Есептік жазба және баптаулар');
    final bar = tester.getRect(find.byType(AppBar));

    expect(tester.getRect(title).top, greaterThanOrEqualTo(bar.top));
    expect(tester.getRect(title).bottom, lessThanOrEqualTo(bar.bottom));
    expect(
      tester.widget<Text>(title).style!.fontSize,
      tester.element(title).text.screenTitle.fontSize,
    );
  });
}
