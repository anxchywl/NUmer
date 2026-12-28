import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/account/monster/monster_index.dart';
import 'package:numer_app/features/account/widgets/settings/settings_hold_button.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/shared/widgets/choice_row.dart';
import 'package:numer_app/shared/widgets/color_swatches.dart';
import 'package:numer_app/shared/widgets/custom_color_picker.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../shared/sheet_focus_harness.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_fakes.dart';

const _phrase = 'I really want to delete my account';

Future<SettingsState> _open(
  WidgetTester tester,
  String row, {
  SettingsAuth? auth,
  SettingsSync? sync,
}) async {
  final state = await pumpSettings(
    tester,
    const SettingsScreen(),
    auth: auth,
    sync: sync,
  );
  // the last rows are built once they are scrolled to
  await tester.scrollUntilVisible(
    find.text(row),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await _tap(tester, find.text(row));
  return state;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _hold(WidgetTester tester, Duration duration) async {
  final hold = await tester.startGesture(
    tester.getCenter(find.byType(HoldToConfirmButton)),
  );
  // the press registers after the gesture arena settles
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump(duration);
  await tester.pump(const Duration(milliseconds: 100));
  await hold.up();
  await tester.pumpAndSettle();
}

Future<void> _toPassword(WidgetTester tester) async {
  await _hold(tester, const Duration(seconds: 5));
  await tester.enterText(find.byType(TextField), _phrase);
  await tester.pump();
  await _tap(tester, find.widgetWithText(FilledButton, 'Continue'));
}

void main() {
  testWidgets('the streak levels can be looked through', (tester) async {
    // the stars never stand still otherwise
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _open(tester, 'Streak levels');

    expect(find.text('First star'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-250, 0));
    await tester.pumpAndSettle();

    expect(find.text('Second star'), findsOneWidget);
    expect(find.text('3 days left'), findsOneWidget);
  });

  testWidgets('sounds and vibration are switched off on their own', (
    tester,
  ) async {
    await _open(tester, 'Sounds and vibration');
    await _tap(tester, find.text('Sounds'));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('touch_sounds_v1'), isFalse);
    expect(prefs.getBool('touch_vibration_v1'), isNull);
    await _tap(tester, find.text('Vibration'));
    expect(prefs.getBool('touch_vibration_v1'), isFalse);
  });

  setUp(
    () => PackageInfo.setMockInitialValues(
      appName: 'Numer',
      packageName: 'numer',
      version: '2.0.0',
      buildNumber: '20',
      buildSignature: '',
    ),
  );

  testWidgets('a choice is made with one tap and closes', (tester) async {
    final state = await _open(tester, 'Progress bar');
    expect(find.widgetWithText(NumerSheetBar, 'Progress bar'), findsOneWidget);

    await _tap(tester, find.text('Day goal'));

    expect(state.views, [ProgressView.day]);
    expect(find.byType(NumerSheetBar), findsNothing);
    expect(find.text('Day goal'), findsOneWidget);
  });

  testWidgets('a colour saved in an older version can still be chosen', (
    tester,
  ) async {
    final state = await _open(tester, 'Appearance');

    await _tap(tester, find.bySemanticsLabel('Emerald'));
    await _tap(tester, find.bySemanticsLabel('Sea'));

    expect(state.accents.map((color) => color.toARGB32()), [
      0xFF10B981,
      0xFF006994,
    ]);
  });

  testWidgets('the profile fields say inside what to enter', (tester) async {
    await _open(tester, 'Aru Bek');

    expect(find.byType(NumerFormField), findsNWidgets(4));
    expect(find.byType(NumerFormLabel), findsNothing);
    expect(find.textContaining('/30'), findsNothing);
    for (final hint in [
      'Name',
      'Major',
      'Phone or Telegram',
      'Personal goal',
    ]) {
      expect(find.text(hint), findsOneWidget);
    }
  });

  testWidgets('the profile has a check only while something changed', (
    tester,
  ) async {
    stopMotion(tester);
    await _open(tester, 'Aru Bek');
    bool isShown() => tester
        .widget<NumerSheetBarAction>(find.byType(NumerSheetBarAction))
        .isShown;
    final name = find.byType(TextFormField).first;
    expect(isShown(), isFalse);

    await tester.enterText(name, 'Dana');
    await tester.pump();
    expect(isShown(), isTrue);

    await tester.enterText(name, 'Aru Bek');
    await tester.pump();
    expect(isShown(), isFalse);

    await _tap(tester, find.text('Generate'));
    expect(isShown(), isTrue);
  });

  testWidgets('the accent colours fill the width of the pop-up', (
    tester,
  ) async {
    await _open(tester, 'Appearance');

    final row = tester.getRect(
      find.descendant(
        of: find.byType(ColorSwatches),
        matching: find.byType(Row),
      ),
    );
    final page = tester.getSize(find.byType(MaterialApp));

    expect(row.right, greaterThan(page.width));
  });

  testWidgets('a colour picked right before closing is kept', (tester) async {
    final state = await _open(tester, 'Appearance');
    await _tap(tester, find.bySemanticsLabel('Custom color'));
    expect(state.accents, isEmpty);

    expect(find.byType(NumerModeSwitch), findsNothing);
    await tester.tapAt(tester.getCenter(find.byType(CustomColorPicker)));
    await tester.pump();
    await tester.tapAt(const Offset(195, 5));
    await tester.pumpAndSettle();

    expect(state.accents, hasLength(1));
  });

  testWidgets('done leads from the palette back to the colours', (
    tester,
  ) async {
    await _open(tester, 'Appearance');
    await _tap(tester, find.bySemanticsLabel('Custom color'));
    expect(find.byType(ColorSwatches), findsNothing);

    await _tap(tester, find.text('Done'));
    expect(find.byType(CustomColorPicker), findsNothing);
    expect(find.byType(ColorSwatches), findsOneWidget);
  });

  testWidgets('a notification flips by its row and by its switch', (
    tester,
  ) async {
    await _open(tester, 'Notifications');
    List<bool> values() => [
      for (final view in tester.widgetList<Switch>(find.byType(Switch)))
        view.value,
    ];
    expect(values(), [true, true, true]);

    await _tap(tester, find.text('Nudges from groups'));
    await _tap(tester, find.byType(Switch).last);

    expect(values(), [true, false, false]);
    expect(find.text('1 on'), findsOneWidget);
  });

  testWidgets('the profile is saved from its header', (tester) async {
    stopMotion(tester);
    final auth = SettingsAuth();
    final state = await _open(tester, 'Aru Bek', auth: auth);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Aru Bek'),
      'Dana',
    );
    await tester.pump();
    await _tap(tester, find.text('Generate'));
    await _tap(tester, find.byTooltip('Save'));

    expect(auth.names, ['Dana']);
    expect(state.saved.single, containsPair('name', 'Dana'));
    expect(state.saved.single, containsPair('major', 'Biology'));
    expect(
      state.saved.single,
      containsPair('avatar', greaterThanOrEqualTo(monsterOffset)),
    );
    expect(find.byType(NumerSheetBar), findsNothing);
  });

  testWidgets('the profile takes every character', (tester) async {
    final state = await _open(tester, 'Aru Bek');
    for (final (index, text) in [
      (1, 'economics'),
      (2, 't.me/aru.bek+1'),
      (3, 'Read (more)! "Why?"'),
    ]) {
      await tester.enterText(find.byType(TextFormField).at(index), text);
      await tester.pump();
    }
    await _tap(tester, find.byTooltip('Save'));

    expect(state.saved.single, {
      ...state.saved.single,
      'major': 'Economics',
      'contact': 't.me/aru.bek+1',
      'goal': 'Read (more)! "Why?"',
    });
  });

  testWidgets('typing in the profile leaves one field and done', (
    tester,
  ) async {
    await _open(tester, 'Aru Bek');
    final major = find.widgetWithText(TextFormField, 'Biology');

    await typeIn(tester, major);

    expect(find.byType(TextFormField), findsOneWidget);
    expect(find.byTooltip('Save'), findsNothing);
    expect(find.text('Generate'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Done'), findsOneWidget);
  });

  testWidgets('the language can follow the phone again', (tester) async {
    final state = await _open(tester, 'Language');
    await _tap(tester, find.widgetWithText(ChoiceRow, 'Русский'));
    await _tap(tester, find.text('Language'));
    bool isChosen(String label) => tester
        .widget<ChoiceRow>(find.widgetWithText(ChoiceRow, label))
        .isChosen;
    expect((isChosen('Русский'), isChosen('System')), (true, false));
    await _tap(tester, find.text('System'));
    expect(state.locales, [const Locale('ru'), null]);

    await _tap(tester, find.text('Language'));
    expect((isChosen('English'), isChosen('System')), (false, true));
  });

  testWidgets('letting go before five seconds deletes nothing', (tester) async {
    await _open(tester, 'Delete account');

    await _hold(tester, const Duration(milliseconds: 4500));

    expect(find.byType(HoldToConfirmButton), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('a screen reader confirms with one action', (tester) async {
    final semantics = tester.ensureSemantics();
    await _open(tester, 'Delete account');

    final button = find.semantics.byLabel('Hold to delete');
    expect(button, findsOne);
    tester.semantics.tap(button);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('only the phrase leads to the password', (tester) async {
    await _open(tester, 'Delete account');
    await _hold(tester, const Duration(seconds: 5));
    final next = find.widgetWithText(FilledButton, 'Continue');

    await tester.enterText(find.byType(TextField), 'delete');
    await tester.pump();

    expect(tester.widget<FilledButton>(next).onPressed, isNull);
  });

  testWidgets('a wrong password stays and can be tried again', (tester) async {
    final auth = SettingsAuth()..failure = DeleteAccountFailure.wrongPassword;
    final state = await _open(tester, 'Delete account', auth: auth);
    await _toPassword(tester);

    await tester.enterText(find.byType(TextField), 'wrong');
    await tester.pump();
    await _tap(tester, find.widgetWithText(FilledButton, 'Delete forever'));

    expect(find.text('Wrong password. Try again.'), findsOneWidget);
    expect(auth.passwords, ['wrong']);
    expect(state.stops, 0);
  });

  testWidgets('a google account is asked for no password', (tester) async {
    final auth = SettingsAuth()
      ..deletesWithPassword = false
      ..failure = DeleteAccountFailure.otherAccount;
    final state = await _open(tester, 'Delete account', auth: auth);
    await _toPassword(tester);

    expect(auth.passwords, [null]);
    expect(find.text('Choose the account you use in NUmer.'), findsOneWidget);
    expect(state.stops, 0);

    auth.failure = null;
    await _tap(tester, find.widgetWithText(FilledButton, 'Continue'));
    expect(state.stops, 1);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('nothing closes the pop-up while it deletes', (tester) async {
    final answer = Completer<void>();
    final auth = SettingsAuth()..answer = answer.future;
    final sync = SettingsSync();
    final state = await _open(tester, 'Delete account', auth: auth, sync: sync);
    await _toPassword(tester);
    await tester.enterText(find.byType(TextField), 'right');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete forever'));
    await tester.pump();

    await tester.tapAt(const Offset(195, 5));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(TextField), findsOneWidget);

    answer.complete();
    await tester.pumpAndSettle();

    expect(state.stops, 1);
    expect(sync.pushes, 1);
    expect(find.byType(TextField), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
