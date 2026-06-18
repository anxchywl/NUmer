import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_ui/numer_ui.dart';

final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGA'
  'WjR9awAAAABJRU5ErkJggg==',
);

Future<void> _pump(
  WidgetTester tester,
  Widget avatar, {
  Brightness brightness = Brightness.light,
}) => tester.pumpWidget(
  MaterialApp(
    theme: NumerTheme.build(seed: Colors.indigo, brightness: brightness),
    home: Center(child: avatar),
  ),
);

Color? _fill(WidgetTester tester) =>
    (tester.widget<Container>(find.byType(Container)).decoration!
            as BoxDecoration)
        .color;

void main() {
  for (final (name, expected) in [
    ('Aru Serik', 'AS'),
    ('  aru  ', 'A'),
    ('Айгүл Нұр Сұлтан', 'АН'),
    ('', ''),
    (null, ''),
  ]) {
    test('initials of "$name"', () => expect(avatarInitials(name), expected));
  }

  for (final brightness in Brightness.values) {
    testWidgets('no choice shows initials on the accent, ${brightness.name}', (
      tester,
    ) async {
      await _pump(
        tester,
        const UniversalAvatar(name: 'Aru Serik', size: 32),
        brightness: brightness,
      );
      final scheme = Theme.of(
        tester.element(find.byType(UniversalAvatar)),
      ).colorScheme;

      expect(find.text('AS'), findsOneWidget);
      expect(_fill(tester), scheme.primaryContainer);
      expect(tester.getSize(find.byType(UniversalAvatar)), const Size(32, 32));
    });
  }

  testWidgets('an unknown index counts as no choice', (tester) async {
    await _pump(
      tester,
      const UniversalAvatar(name: 'Aru', avatarIndex: 100000, size: 32),
    );
    expect(find.text('A'), findsOneWidget);
  });

  testWidgets('no name leaves the person icon', (tester) async {
    await _pump(tester, const UniversalAvatar(size: 32));
    expect(find.byIcon(Icons.person), findsOneWidget);
  });

  testWidgets('a chosen icon keeps showing', (tester) async {
    await _pump(
      tester,
      const UniversalAvatar(name: 'Aru', avatarIndex: 0, size: 32),
    );
    expect(find.byIcon(profileAvatarOptions[0].icon), findsOneWidget);
    expect(find.text('A'), findsNothing);
  });

  testWidgets('a saved photo keeps showing', (tester) async {
    await _pump(
      tester,
      UniversalAvatar(name: 'Aru', avatarImageBytes: _pixel, size: 32),
    );
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('A'), findsNothing);
  });
}
