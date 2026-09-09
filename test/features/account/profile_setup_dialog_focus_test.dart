import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/account/monster/monster_index.dart';

import '../../shared/sheet_focus_harness.dart';

Future<void> _open(BuildContext context) => showGeneralDialog<void>(
  context: context,
  pageBuilder: (_, _, _) => ProfileSetupDialog(
    formBuilder: (focus) => ProfileForm(
      focusMode: focus,
      initialName: 'Aru',
      autofocusName: true,
      primaryButtonLabel: 'Save profile',
      onSubmit: (_) async {},
    ),
  ),
);

void main() {
  testWidgets('profile setup keeps the typed field and done', (tester) async {
    stopMotion(tester);
    await openSheet(tester, _open);

    await typeIn(tester, fieldLabeled('Name'));

    expect(find.textContaining('Welcome'), findsNothing);
    expect(fieldLabeled('Major'), findsNothing);
    expect(find.text('Save profile'), findsNothing);
    expectAboveKeyboard(tester, fieldLabeled('Name'));
    expectAboveKeyboard(tester, find.widgetWithText(FilledButton, 'Done'));

    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();

    expect(fieldLabeled('Name'), findsNothing);
    expect(fieldLabeled('Major'), findsOneWidget);

    await tapDone(tester);

    expect(find.textContaining('Welcome'), findsOneWidget);
    expect(fieldLabeled('Name'), findsOneWidget);
    expect(find.text('Save profile'), findsOneWidget);
  });

  testWidgets('done after another field leaves nothing focused', (
    tester,
  ) async {
    stopMotion(tester);
    await openSheet(tester, _open);
    expect(focusedFields(tester), 1);
    await showKeyboard(tester);

    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    expect(fieldLabeled('Major'), findsOneWidget);

    await tapDone(tester);

    expect(focusedFields(tester), 0);
    expect(tester.testTextInput.isVisible, isFalse);
    expect(find.text('Save profile'), findsOneWidget);
  });

  testWidgets('everybody starts with a character of their own', (tester) async {
    ProfileFormData? saved;
    stopMotion(tester);
    await openSheet(
      tester,
      (context) => showGeneralDialog<void>(
        context: context,
        pageBuilder: (_, _, _) => ProfileSetupDialog(
          formBuilder: (focus) => ProfileForm(
            focusMode: focus,
            initialName: 'Aru',
            primaryButtonLabel: 'Save profile',
            onSubmit: (data) async => saved = data,
          ),
        ),
      ),
    );

    await tester.ensureVisible(find.text('Save profile'));
    await tester.tap(find.text('Save profile'));
    await tester.pump();

    expect(saved?.avatarIndex, greaterThanOrEqualTo(monsterOffset));
    await tester.pump(const Duration(seconds: 3));
  });
}
