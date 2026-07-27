import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'groups_harness.dart';

final _finger = find.byType(NudgeButton);

Future<FakeGroups> _pump(
  WidgetTester tester, {
  bool allowsNudges = true,
  bool canReceiveNudges = true,
  bool isStudying = false,
  DateTime? cooldown,
}) async {
  final groups = FakeGroups()..cooldown.value = cooldown;
  rankAll(groups, [
    student('me', 10),
    student(
      'aru',
      0,
      name: 'Aruzhan',
      allowsNudges: allowsNudges,
      canReceiveNudges: canReceiveNudges,
      isStudying: isStudying,
    ),
  ]);
  await pumpGroups(tester, groups);
  return groups;
}

void main() {
  testWidgets('quick taps send one nudge, then say how long to wait', (
    tester,
  ) async {
    final groups = await _pump(tester);
    groups.answer = Completer();

    await tester.tap(_finger);
    await tester.tap(_finger);
    await tester.pump();
    await tester.tap(_finger);
    await settle(tester);

    expect(groups.calls, ['nudge aru']);
    expect(find.textContaining('59'), findsOneWidget);
    groups.answer!.complete();
    await tester.pump(const Duration(seconds: 6));
  });

  for (final (message, shown) in [
    ('Daily nudge limit reached.', null),
    (
      'You already nudged this person. Try again later.',
      'You already nudged this person. Try again later.',
    ),
  ]) {
    testWidgets('a refusal gives the finger back: $message', (tester) async {
      final groups = await _pump(tester);
      groups.failure = StateError(message);
      await tester.tap(_finger);
      await settle(tester);

      expect(find.byType(SnackBar), findsOneWidget);
      if (shown != null) expect(find.text(shown), findsOneWidget);
      expect(tester.widget<NudgeButton>(_finger).nudged, isFalse);
      await tester.pump(const Duration(seconds: 6));
    });
  }

  for (final (allows, canReceive) in [(false, true), (true, false)]) {
    testWidgets('no nudge when allowed $allows, reachable $canReceive', (
      tester,
    ) async {
      final groups = await _pump(
        tester,
        allowsNudges: allows,
        canReceiveNudges: canReceive,
      );
      final l10n = AppLocalizations.of(tester.element(_finger))!;
      await tester.tap(_finger);
      await settle(tester);

      expect(
        find.text(
          allows ? l10n.memberCannotReceiveNudges : l10n.userProhibitedNudge,
        ),
        findsOneWidget,
      );
      expect(groups.calls, isEmpty);
      await tester.pump(const Duration(seconds: 6));
    });
  }

  testWidgets('the finger rests on somebody who is studying', (tester) async {
    await _pump(tester, isStudying: true);
    expect(tester.widget<NudgeButton>(_finger).isStill, isTrue);
  });

  testWidgets('a nudge of the last hour is shown as used', (tester) async {
    final groups = await _pump(
      tester,
      cooldown: DateTime.now().subtract(const Duration(minutes: 20)),
    );
    expect(tester.widget<NudgeButton>(_finger).nudged, isTrue);

    await tester.tap(_finger);
    await settle(tester);
    expect(groups.calls, isEmpty);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('the finger is a target of 48 and opens no sheet', (
    tester,
  ) async {
    await _pump(tester);
    expect(tester.getSize(_finger), const Size(48, 48));

    await tester.tap(_finger);
    await settle(tester);
    expect(find.byType(UserSubjectsBottomSheet), findsNothing);
  });
}
