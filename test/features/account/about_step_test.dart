import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/widgets/settings/about_step.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'settings_fakes.dart';

const _policy = 'https://example.test/privacy';

Future<List<(Uri, LaunchMode)>> _pump(
  WidgetTester tester,
  String privacyUrl, {
  bool opens = true,
}) async {
  final calls = <(Uri, LaunchMode)>[];
  await pumpSettings(
    tester,
    Scaffold(
      body: AboutStep(
        info: PackageInfo(
          appName: 'Numer',
          packageName: 'numer',
          version: '2.0.0',
          buildNumber: '20',
        ),
        privacyUrl: privacyUrl,
        launch: (url, {mode = LaunchMode.platformDefault}) async {
          calls.add((url, mode));
          return opens;
        },
      ),
    ),
  );
  return calls;
}

void main() {
  testWidgets('an empty privacy address hides its row', (tester) async {
    await _pump(tester, '');

    expect(find.text('Privacy policy'), findsNothing);
    expect(find.text('Contact support'), findsOneWidget);
    expect(find.text('2.0.0 (20)'), findsOneWidget);
  });

  testWidgets('the rows open the policy outside and the support mail', (
    tester,
  ) async {
    final calls = await _pump(tester, _policy);

    await tester.tap(find.text('Privacy policy'));
    await tester.tap(find.text('Contact support'));
    await tester.pump();

    expect(calls.first, (Uri.parse(_policy), LaunchMode.externalApplication));
    expect(calls.last.$1.scheme, 'mailto');
    expect(find.text('Could not open the link.'), findsNothing);
  });

  testWidgets('a link that cannot open shows a message', (tester) async {
    await _pump(tester, '', opens: false);

    await tester.tap(find.text('Contact support'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Could not open the link.'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });
}
