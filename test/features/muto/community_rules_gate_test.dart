import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/muto/muto.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _uid = 'student-1';
const _otherUid = 'student-2';
const _key = 'muto_rules_accepted_v1_$_uid';
const _otherKey = 'muto_rules_accepted_v1_$_otherUid';

Future<BuildContext> _pumpHost(WidgetTester tester) async {
  const gateHost = Key('gate host');
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Navigator(
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (_) => const SizedBox(key: gateHost),
        ),
      ),
    ),
  );
  return tester.element(find.byKey(gateHost));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('opens on the root navigator and saves acceptance for the uid', (
    tester,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final context = await _pumpHost(tester);
    final accepted = confirmCommunityRules(context, prefs, _uid);
    await tester.pumpAndSettle();

    expect(find.byType(CommunityRulesScreen), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
    expect(Navigator.of(context).canPop(), isFalse);
    expect(Navigator.of(context, rootNavigator: true).canPop(), isTrue);
    expect(prefs.containsKey(_key), isFalse);

    await tester.tap(find.widgetWithText(FilledButton, 'Accept'));
    await tester.pumpAndSettle();

    expect(await accepted, isTrue);
    expect(prefs.getBool(_key), isTrue);
    expect(find.byType(CommunityRulesScreen), findsNothing);
  });

  testWidgets('back declines without saving acceptance', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final context = await _pumpHost(tester);
    final accepted = confirmCommunityRules(context, prefs, _uid);
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(await accepted, isFalse);
    expect(prefs.containsKey(_key), isFalse);
    expect(find.byType(CommunityRulesScreen), findsNothing);
  });

  testWidgets('skips the screen for the accepted uid and asks another uid', (
    tester,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
    final context = await _pumpHost(tester);

    expect(await confirmCommunityRules(context, prefs, _uid), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(CommunityRulesScreen), findsNothing);

    final accepted = confirmCommunityRules(context, prefs, _otherUid);
    await tester.pumpAndSettle();
    expect(find.byType(CommunityRulesScreen), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Accept'));
    await tester.pumpAndSettle();

    expect(await accepted, isTrue);
    expect(prefs.getBool(_otherKey), isTrue);
    expect(prefs.getBool(_key), isTrue);
  });
}
