import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/account/monster/monster_index.dart';
import 'package:numer_app/features/account/monster/monster_stage.dart';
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

Future<void> _show(WidgetTester tester, Widget page) => openSheet(
  tester,
  (context) =>
      showGeneralDialog<void>(context: context, pageBuilder: (_, _, _) => page),
);

Future<void> _open(WidgetTester tester) => _show(
  tester,
  ChangeNotifierProvider<AuthController>(
    create: (_) => _Auth(),
    child: ProfileSetupScreen(onSignOut: () {}),
  ),
);

Finder _field(String hint) => find.byWidgetPredicate(
  (widget) => widget is NumerFormField && widget.hint == hint,
);

Future<void> _press(WidgetTester tester, String tooltip) async {
  await tester.tap(find.byTooltip(tooltip));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('each step asks one thing and all of it is kept', (tester) async {
    ProfileSetupData? saved;
    stopMotion(tester);
    await _show(
      tester,
      ProfileSetupSteps(
        name: 'Aru',
        checks: null,
        canFinish: true,
        onFinish: (data) async => saved = data,
        onSignOut: () {},
      ),
    );
    expect(find.text('Who are you today?'), findsOneWidget);
    expect(find.byTooltip('Back').hitTestable(), findsNothing);
    final first = tester.widget<MonsterStage>(find.byType(MonsterStage)).index;
    await tester.tap(find.text('Generate'));
    await tester.pumpAndSettle();
    final chosen = tester.widget<MonsterStage>(find.byType(MonsterStage)).index;
    expect(chosen, isNot(first));
    await tester.enterText(find.byType(TextField), 'Dana');
    await tester.pumpAndSettle();

    await _press(tester, 'Next');
    expect(find.byType(MonsterStage), findsNothing);
    await typeIn(tester, _field('Major'));
    await tester.enterText(_field('Major'), 'aero');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mechanical and Aerospace Engineering'));
    await tester.pump();
    await hideKeyboard(tester);

    await _press(tester, 'Next');
    await typeIn(tester, _field('Phone or Telegram'));
    await tester.enterText(_field('Phone or Telegram'), '@dana');
    await tapDone(tester);
    expect(
      tester.widget<MonsterStage>(find.byType(MonsterStage)).index,
      chosen,
    );

    await tester.tap(find.text('Finish setup'));
    await tester.pumpAndSettle();
    expect(saved!.name, 'Dana');
    expect(saved!.avatarIndex, chosen);
    expect(saved!.avatarIndex, greaterThanOrEqualTo(monsterOffset));
    expect(saved!.major, 'Mechanical and Aerospace Engineering');
    expect(saved!.contact, '@dana');
  });

  testWidgets('free text is no major', (tester) async {
    stopMotion(tester);
    await _open(tester);
    await _press(tester, 'Next');
    await typeIn(tester, _field('Major'));
    await tester.enterText(_field('Major'), 'wizardry');
    await tester.pumpAndSettle();
    expect(find.text('Nothing found'), findsOneWidget);
    await tapDone(tester);
    expect(find.text('wizardry'), findsNothing);
  });

  testWidgets('nobody goes on without a name', (tester) async {
    stopMotion(tester);
    await _open(tester);
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await _press(tester, 'Next');
    expect(find.text('Who are you today?'), findsOneWidget);
    await tester.fling(
      find.text('Who are you today?'),
      const Offset(-200, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('Who are you today?'), findsOneWidget);
  });

  testWidgets('a swipe, the arrow and the back of the phone change the step', (
    tester,
  ) async {
    stopMotion(tester);
    await _open(tester);
    Future<void> fling(String words, double by) async {
      await tester.fling(find.text(words), Offset(by, 0), 1000);
      await tester.pumpAndSettle();
    }

    await fling('Who are you today?', -200);
    await fling('What do you study?', -200);
    expect(find.text('Last bit'), findsOneWidget);
    await fling('Last bit', 200);
    expect(find.text('What do you study?'), findsOneWidget);
    await _press(tester, 'Next');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('What do you study?'), findsOneWidget);
    await _press(tester, 'Back');
    expect(find.text('Aru'), findsOneWidget);
  });

  testWidgets('a typed field stands alone right over the keyboard', (
    tester,
  ) async {
    stopMotion(tester);
    await _open(tester);
    await typeIn(tester, find.byType(TextField));
    expect(find.byType(MonsterStage), findsNothing);
    expect(find.byTooltip('Next'), findsNothing);
    final done = find.widgetWithText(FilledButton, 'Done');
    expectAboveKeyboard(tester, find.text('Aru'));
    expectAboveKeyboard(tester, done);
    expect(
      tester.getTopLeft(done).dy - tester.getBottomLeft(find.text('Aru')).dy,
      lessThan(60),
    );
    await tapDone(tester);
    expect(focusedFields(tester), 0);
    expect(find.byType(MonsterStage), findsOneWidget);
  });

  for (final size in const [Size(320, 568), Size(390, 844)]) {
    testWidgets('every step fits a page of $size while the keyboard moves', (
      tester,
    ) async {
      stopMotion(tester);
      await _open(tester);
      tester.view.physicalSize = size * tester.view.devicePixelRatio;
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      Future<void> run(int frames) async {
        for (var frame = 0; frame < frames; frame++) {
          await tester.pump(const Duration(milliseconds: 16));
          expect(tester.takeException(), isNull);
        }
      }

      Future<void> moveKeyboard(Iterable<int> steps) async {
        for (final step in steps) {
          tester.view.viewInsets = FakeViewPadding(
            bottom: 260 * step / 3 * tester.view.devicePixelRatio,
          );
          await run(1);
        }
        await run(40);
      }

      await run(5);
      for (var step = 0; step < 3; step++) {
        final field = find.byType(TextField);
        await tester.ensureVisible(field);
        await tester.tap(field);
        await moveKeyboard(Iterable.generate(4));
        expect(find.widgetWithText(FilledButton, 'Done'), findsOneWidget);
        FocusManager.instance.primaryFocus?.unfocus();
        await moveKeyboard(Iterable.generate(4, (step) => 3 - step));
        if (step < 2) await tester.tap(find.byTooltip('Next'));
        await run(40);
      }
    });
  }
}
