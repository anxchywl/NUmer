import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import '../../shared/sheet_focus_harness.dart';

class _Auth extends ChangeNotifier implements AuthController {
  @override
  User? get currentUser => null;
  @override
  Map<String, dynamic>? get profile => const {'profileName': 'Aru'};
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('the form is centred, a typed field stands over the keyboard', (
    tester,
  ) async {
    stopMotion(tester);
    await openSheet(
      tester,
      (context) => showGeneralDialog<void>(
        context: context,
        pageBuilder: (_, _, _) => ChangeNotifierProvider<AuthController>(
          create: (_) => _Auth(),
          child: ProfileSetupScreen(onSignOut: () {}),
        ),
      ),
    );
    final form = tester.getRect(find.byType(ProfileForm));
    final page = tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(form.top, greaterThan(100));
    expect(page - form.bottom, greaterThan(60));

    await typeIn(
      tester,
      find.byWidgetPredicate(
        (widget) => widget is NumerFormField && widget.hint == 'Name',
      ),
    );
    final keyboard =
        tester.view.viewInsets.bottom / tester.view.devicePixelRatio;
    final done = tester.getRect(find.widgetWithText(FilledButton, 'Done'));
    final gap = page - keyboard - done.bottom;
    expect(gap, inInclusiveRange(0, 60));
  });
}
