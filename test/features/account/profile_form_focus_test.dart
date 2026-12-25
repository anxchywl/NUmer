import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/account/monster/monster_generator.dart';
import 'package:numer_app/features/account/monster/monster_index.dart';
import 'package:numer_app/shared/widgets/sheet_focus.dart';

import '../../shared/sheet_focus_harness.dart';

Future<void> _open(BuildContext context) => showGeneralDialog<void>(
  context: context,
  pageBuilder: (_, _, _) => _Host(
    formBuilder: (focus) => ProfileForm(
      focusMode: focus,
      initialName: 'Aru',
      autofocusName: true,
      primaryButtonLabel: 'Save profile',
      onSubmit: (_) async {},
    ),
  ),
);

class _Host extends StatefulWidget {
  const _Host({required this.formBuilder});

  final Widget Function(NumerSheetFocusMode focus) formBuilder;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  final _focus = NumerSheetFocusMode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SheetFocusBuilder(
    focus: _focus,
    builder: (context) => Scaffold(
      body: SingleChildScrollView(child: widget.formBuilder(_focus)),
    ),
  );
}

Finder _field(String label) => find.byWidgetPredicate(
  (widget) => widget is NumerFormField && widget.hint == label,
);

void main() {
  testWidgets('profile setup keeps the typed field and done', (tester) async {
    stopMotion(tester);
    await openSheet(tester, _open);

    await typeIn(tester, _field('Name'));

    expect(find.byType(MonsterGenerator), findsNothing);
    expect(_field('Major'), findsNothing);
    expect(find.text('Save profile'), findsNothing);
    expectAboveKeyboard(tester, _field('Name'));
    expectAboveKeyboard(tester, find.widgetWithText(FilledButton, 'Done'));

    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();

    expect(_field('Name'), findsNothing);
    expect(_field('Major'), findsOneWidget);

    await tapDone(tester);

    expect(_field('Name'), findsOneWidget);
    expect(find.text('Save profile'), findsOneWidget);
  });

  testWidgets('a major is picked from the list, free text is not kept', (
    tester,
  ) async {
    stopMotion(tester);
    await openSheet(tester, _open);
    await typeIn(tester, _field('Major'));
    await tester.enterText(_field('Major'), 'aero');
    await tester.pumpAndSettle();
    expectAboveKeyboard(tester, find.widgetWithText(FilledButton, 'Done'));

    await tester.tap(find.text('Mechanical and Aerospace Engineering'));
    await tester.pumpAndSettle();
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();

    expect(find.text('Save profile'), findsOneWidget);
    expect(find.text('Mechanical and Aerospace Engineering'), findsOneWidget);

    await typeIn(tester, _field('Major'));
    await tester.enterText(_field('Major'), 'wizardry');
    await tester.pumpAndSettle();
    expect(find.text('Nothing found'), findsOneWidget);
    await tapDone(tester);

    expect(find.text('wizardry'), findsNothing);
    expect(find.text('Mechanical and Aerospace Engineering'), findsOneWidget);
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
    expect(_field('Major'), findsOneWidget);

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
        pageBuilder: (_, _, _) => _Host(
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
