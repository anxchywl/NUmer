import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:provider/provider.dart';

import '../../shared/sheet_focus_harness.dart';

class _State extends ChangeNotifier implements AppState {
  @override
  int get streakCount => 0;

  @override
  bool get hasStudyToday => false;

  @override
  ThemeMode get themeMode => ThemeMode.light;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Auth extends ChangeNotifier implements AuthController {
  @override
  bool get isBusy => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _open(WidgetTester tester) async {
  stopMotion(tester);
  await openSheet(
    tester,
    (context) => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const AuthScreen())),
    providers: [
      ChangeNotifierProvider<AppState>(create: (_) => _State()),
      ChangeNotifierProvider<AuthController>(create: (_) => _Auth()),
    ],
  );
}

Finder _anyField() => find.byType(TextField, skipOffstage: false);

void main() {
  testWidgets('signing in leaves the typed field and done', (tester) async {
    await _open(tester);
    await typeIn(tester, fieldLabeled('Email address'));

    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(NumerModeSwitch), findsNothing);
    expect(find.text('NUmer'), findsNothing);
    expectAboveKeyboard(tester, find.widgetWithText(FilledButton, 'Done'));
    // a password manager fills both at once
    expect(_anyField(), findsNWidgets(2));

    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    expect(fieldLabeled('Password'), findsOneWidget);
    expect(focusedFields(tester), 1);

    await tapDone(tester);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.byType(NumerModeSwitch), findsOneWidget);
  });

  testWidgets('registering goes through its fields one by one', (tester) async {
    await _open(tester);
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    await typeIn(tester, find.byType(TextField).first);

    for (var i = 0; i < 2; i++) {
      expect(find.byType(TextField), findsOneWidget);
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
    }
    expect(fieldLabeled('Password'), findsOneWidget);

    await tapDone(tester);
    expect(find.byType(TextField), findsNWidgets(3));
  });

  testWidgets('every button without words has a name', (tester) async {
    final semantics = tester.ensureSemantics();
    await _open(tester);
    for (final label in ['Appearance, Light', 'Language, English']) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        containsSemantics(isButton: true, hasTapAction: true),
        reason: label,
      );
    }
    await tester.tap(find.byTooltip('Show password'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Hide password'), findsOneWidget);

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Show password'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a name in Kazakh letters can be registered', (tester) async {
    await _open(tester);
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Әсел-Мария');

    expect(find.text('Әсел-Мария'), findsOneWidget);
  });
}
