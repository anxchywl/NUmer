import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/widgets/delete_account_sheet.dart';
import 'package:numer_app/features/account/widgets/settings/settings_delete_phrase_sheet.dart';

import '../../shared/sheet_focus_harness.dart';

void main() {
  testWidgets('the password sheet keeps the field and delete', (tester) async {
    await openSheet(
      tester,
      (context) => showDeleteAccountSheet(context, onDelete: (_) async => null),
    );

    await typeIn(tester, find.byType(TextField));

    expect(find.textContaining('Enter your password'), findsNothing);
    expect(find.text('Cancel'), findsNothing);
    expectAboveKeyboard(tester, find.widgetWithText(FilledButton, 'Delete'));

    await hideKeyboard(tester);

    expect(find.textContaining('Enter your password'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets('the phrase sheet keeps the phrase and field', (tester) async {
    await openSheet(tester, showDeletePhraseSheet);

    await typeIn(tester, find.byType(TextField));

    expect(find.text('Final confirmation'), findsNothing);
    expect(find.text('Cancel'), findsNothing);
    expect(find.text('I really want to delete my account'), findsOneWidget);
    expectAboveKeyboard(
      tester,
      find.widgetWithText(FilledButton, 'Delete forever'),
    );

    await hideKeyboard(tester);

    expect(find.text('Final confirmation'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });
}
