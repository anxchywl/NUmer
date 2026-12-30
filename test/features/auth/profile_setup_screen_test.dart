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

Future<void> _open(WidgetTester tester) => openSheet(
  tester,
  (context) => showGeneralDialog<void>(
    context: context,
    pageBuilder: (_, _, _) => ChangeNotifierProvider<AuthController>(
      create: (_) => _Auth(),
      child: ProfileSetupScreen(onSignOut: () {}),
    ),
  ),
);

Finder _field(String hint) => find.byWidgetPredicate(
  (widget) => widget is NumerFormField && widget.hint == hint,
);

void main() {
  testWidgets('the form is centred, a typed field stands over the keyboard', (
    tester,
  ) async {
    stopMotion(tester);
    await _open(tester);
    final form = tester.getRect(find.byType(ProfileForm));
    final page = tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(form.top, greaterThan(100));
    expect(page - form.bottom, greaterThan(60));

    await typeIn(tester, _field('Name'));
    final keyboard =
        tester.view.viewInsets.bottom / tester.view.devicePixelRatio;
    final done = tester.getRect(find.widgetWithText(FilledButton, 'Done'));
    final gap = page - keyboard - done.bottom;
    expect(gap, inInclusiveRange(0, 60));
  });

  testWidgets('the form fits on every frame while the keyboard moves', (
    tester,
  ) async {
    stopMotion(tester);
    await _open(tester);
    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    await tester.pump();

    Future<void> moveKeyboard(Iterable<int> steps) async {
      for (final step in steps) {
        tester.view.viewInsets = FakeViewPadding(
          bottom: 336 * step / 3 * tester.view.devicePixelRatio,
        );
        await tester.pump(const Duration(milliseconds: 16));
        expect(tester.takeException(), isNull);
      }
      for (var frame = 0; frame < 40; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(tester.takeException(), isNull);
      }
    }

    await tester.tap(_field('Major'));
    await tester.pump();
    await moveKeyboard(Iterable.generate(4));
    expect(find.widgetWithText(FilledButton, 'Done'), findsOneWidget);

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await moveKeyboard(Iterable.generate(4, (step) => 3 - step));
    expect(find.byType(ProfileForm), findsOneWidget);
  });
}
