import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:provider/provider.dart';

import '../../shared/sheet_focus_harness.dart';

class _State extends ChangeNotifier implements AppState {
  @override
  int get streakCount => 0;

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
    expect(find.text('NUmer'), findsNothing);
    final done = find.widgetWithText(FilledButton, 'Done');
    expectAboveKeyboard(tester, done);
    final view = tester.view;
    final keyboard =
        (view.physicalSize.height - view.viewInsets.bottom) /
        view.devicePixelRatio;
    expect(keyboard - tester.getBottomLeft(done).dy, lessThan(40));
    // a password manager fills both at once
    expect(_anyField(), findsNWidgets(2));

    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    expect(fieldLabeled('Password'), findsOneWidget);
    expect(focusedFields(tester), 1);

    await tapDone(tester);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text('NUmer'), findsOneWidget);
  });

  testWidgets('the keyboard goes through the questions', (tester) async {
    await _open(tester);
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    await typeIn(tester, find.byType(TextField));
    // a password manager saves all three at once
    expect(_anyField(), findsNWidgets(3));

    for (final answer in ['Aru', 'aru@example.com']) {
      await tester.enterText(find.byType(TextField), answer);
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      expect(focusedFields(tester), 1);
    }
    expect(fieldLabeled('Password'), findsOneWidget);
  });

  testWidgets('a wrong answer keeps its page', (tester) async {
    await _open(tester);
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Next'));
    await tester.pumpAndSettle();

    expect(find.text('Your name'), findsOneWidget);
    expect(find.text('Your email'), findsNothing);
  });

  testWidgets('going back keeps what was typed', (tester) async {
    await _open(tester);
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Aru');
    await tester.tap(find.widgetWithText(FilledButton, 'Next'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'aru@example.com');

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Aru'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Forgot password?'), findsOneWidget);

    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Aru'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Next'));
    await tester.pumpAndSettle();
    expect(find.text('aru@example.com'), findsOneWidget);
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

    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Back'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a name in Kazakh letters can be registered', (tester) async {
    await _open(tester);
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Әсел-Мария');

    expect(find.text('Әсел-Мария'), findsOneWidget);
  });
}
