import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/groups/widgets/group_complaint_footer.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';

Future<void> _pump(
  WidgetTester tester,
  Future<bool> Function(Uri uri) launch, {
  Locale locale = const Locale('en'),
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: NumerTheme.build(
        seed: Colors.indigo,
        brightness: Brightness.light,
      ),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: GroupComplaintFooter(launch: launch)),
    ),
  );
}

void main() {
  const lines = {
    'en': 'Report a group to numer.app.team@gmail.com',
    'ru': 'Пожаловаться на группу: numer.app.team@gmail.com',
    'kk': 'Топқа шағымдану: numer.app.team@gmail.com',
  };

  for (final MapEntry(key: code, value: line) in lines.entries) {
    testWidgets('shows the support address in $code', (tester) async {
      await _pump(tester, (_) async => true, locale: Locale(code));

      expect(find.text(line), findsOneWidget);
    });
  }

  testWidgets('a tap writes to the support address', (tester) async {
    final opened = <Uri>[];
    await _pump(tester, (uri) async {
      opened.add(uri);
      return true;
    });

    await tester.tap(find.byType(NumerPressable));
    await tester.pump();

    expect(opened, [Uri.parse('mailto:numer.app.team@gmail.com')]);
  });

  testWidgets('says so when no mail app opens', (tester) async {
    await _pump(tester, (_) async => false);

    await tester.tap(find.byType(NumerPressable));
    await tester.pump();

    expect(find.text('Could not open the link.'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });
}
