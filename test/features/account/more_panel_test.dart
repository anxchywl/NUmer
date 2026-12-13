import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/config/about_links.dart';
import 'package:numer_app/features/account/widgets/settings/more_panel.dart';
import 'package:url_launcher/url_launcher.dart';

import 'settings_fakes.dart';

const _policy = 'https://example.test/privacy';

Future<List<(Uri, LaunchMode)>> _pump(
  WidgetTester tester,
  String privacyUrl, {
  bool opens = true,
  VoidCallback? onNoMail,
}) async {
  final calls = <(Uri, LaunchMode)>[];
  await pumpSettings(
    tester,
    Scaffold(
      body: MorePanel(
        onExport: () {},
        onNoMail: onNoMail ?? () {},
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
  });

  testWidgets('the rows open the policy outside and the support mail', (
    tester,
  ) async {
    final calls = await _pump(tester, _policy);

    await tester.tap(find.text('Privacy policy'));
    await tester.tap(find.text('Terms of use'));
    await tester.tap(find.text('Contact support'));
    await tester.pump();

    expect(calls, hasLength(3));
    expect(calls.first, (Uri.parse(_policy), LaunchMode.externalApplication));
    expect(calls[1], (
      Uri.parse(termsOfUseUrl),
      LaunchMode.externalApplication,
    ));
    expect(calls.last.$1.scheme, 'mailto');
  });

  testWidgets('without a mail app the address is shown instead', (
    tester,
  ) async {
    var asked = 0;
    await _pump(tester, _policy, opens: false, onNoMail: () => asked++);

    await tester.tap(find.text('Privacy policy'));
    await tester.pumpAndSettle();
    expect(asked, 0);

    await tester.tap(find.text('Contact support'));
    await tester.pumpAndSettle();
    expect(asked, 1);
  });
}
