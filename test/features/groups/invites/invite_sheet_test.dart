import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/groups/invites/invite_sheet.dart';
import 'package:numer_app/features/groups/widgets/group_button.dart';

import '../groups_harness.dart';

const _link = 'numer.web.app/g/k7Qm2XpA';

Future<void> _open(
  WidgetTester tester,
  FakeInvites invites, {
  bool isPublic = false,
  Size size = const Size(390, 844),
  double textScale = 1,
  String language = 'en',
}) async {
  await pumpGroups(
    tester,
    FakeGroups(),
    invites: invites,
    size: size,
    textScale: textScale,
    language: language,
    home: Builder(
      builder: (context) => TextButton(
        onPressed: () =>
            showInviteSheet(context, groupId: 'g1', canChange: !isPublic),
        child: const Text('under'),
      ),
    ),
  );
  await tester.tap(find.text('under'));
  await settle(tester);
}

void main() {
  testWidgets('a tap copies the whole link', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await _open(tester, FakeInvites());
    await tester.tap(find.text(_link));
    await tester.pump();
    expect(copied, 'https://$_link');
    expect(find.text('Copied'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Copy'), findsOneWidget);
  });

  testWidgets('a public link has no time and nothing to replace', (
    tester,
  ) async {
    await _open(tester, FakeInvites(), isPublic: true);
    expect(find.text(_link), findsOneWidget);
    expect(find.text('7 days'), findsNothing);
    expect(find.byTooltip('Replace link'), findsNothing);
  });

  testWidgets('the time moves at once and goes back when it fails', (
    tester,
  ) async {
    final invites = FakeInvites();
    await _open(tester, invites);
    expect(find.text('Until Dec 30 12:00'), findsOneWidget);
    await tester.tap(find.text('1 day'));
    await settle(tester);
    expect(find.text('Until Jan 1 09:00'), findsOneWidget);
    await tester.tap(find.text('Always'));
    await settle(tester);
    expect(find.text('Until you replace it'), findsOneWidget);

    invites
      ..failure = Exception('offline')
      ..failsAt = 'lifetime 30';
    await tester.tap(find.text('30 days'));
    await settle(tester);
    expect(find.text('Could not change the link. Try again.'), findsOneWidget);
    expect(invites.calls, [
      'of',
      'lifetime 1',
      'lifetime 0',
      'lifetime 30',
      'of',
    ]);
    expect(find.text(_link), findsOneWidget);
  });

  testWidgets('replacing asks first and hides the old link meanwhile', (
    tester,
  ) async {
    final invites = FakeInvites();
    await _open(tester, invites);
    await tester.tap(find.byTooltip('Replace link'));
    await settle(tester);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(invites.calls, ['of']);

    invites.answer = Completer();
    await tester.tap(find.byTooltip('Replace link'));
    await settle(tester);
    await tester.tap(find.text('Replace'));
    await settle(tester);
    expect(find.text(_link), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Copy'), findsNothing);
    expect(tester.widget<GroupButton>(find.byType(GroupButton)).onTap, isNull);
    invites.answer!.complete();
    await settle(tester);
    expect(find.text('numer.web.app/g/NEW2link'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Copy'), findsOneWidget);
  });

  testWidgets('a lost answer never leaves the replaced link on show', (
    tester,
  ) async {
    final invites = FakeInvites();
    await _open(tester, invites);
    Future<void> replace() async {
      await tester.tap(find.byTooltip('Replace link'));
      await settle(tester);
      await tester.tap(find.text('Replace'));
      await settle(tester);
    }

    invites
      ..failure = Exception('timeout')
      ..failsAt = 'replace'
      ..losesAnswer = true;
    await replace();
    expect(find.text('numer.web.app/g/NEW2link'), findsOneWidget);
    expect(find.textContaining('Could not change'), findsNothing);

    invites.failsAt = null;
    await replace();
    expect(find.text('Could not load the link.'), findsOneWidget);
    expect(find.textContaining('numer.web.app'), findsNothing);
  });

  testWidgets('a link that did not load can be asked again', (tester) async {
    final invites = FakeInvites()..failure = Exception('offline');
    await _open(tester, invites);
    expect(find.text('Could not load the link.'), findsOneWidget);
    invites.failure = null;
    await tester.tap(find.text('Retry'));
    await settle(tester);
    expect(find.text(_link), findsOneWidget);
  });

  for (final language in ['en', 'ru', 'kk']) {
    testWidgets('fits 320 wide at 1.3 in $language', (tester) async {
      await _open(
        tester,
        FakeInvites(),
        size: const Size(320, 568),
        textScale: 1.3,
        language: language,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
