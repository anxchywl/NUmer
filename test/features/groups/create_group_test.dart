import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide group;
import 'package:numer_ui/numer_ui.dart';
import 'package:numer_app/features/groups/groups.dart';

import 'groups_harness.dart';

Future<FakeGroups> _open(WidgetTester tester) async {
  final groups = FakeGroups()..memberships.value = [];
  await pumpGroups(tester, groups, size: const Size(390, 1200));
  await tester.tap(find.text('Create group'));
  await settle(tester);
  return groups;
}

final _create = find.descendant(
  of: find.byType(CreateGroupSheet),
  matching: find.byTooltip('Create group'),
);

bool _isReady(WidgetTester tester) =>
    tester
        .widget<NumerSheetBarAction>(find.byType(NumerSheetBarAction))
        .onPressed !=
    null;

void main() {
  testWidgets('a public group needs only a name', (tester) async {
    final groups = await _open(tester);
    expect(_isReady(tester), isFalse);
    await tester.enterText(find.byType(TextField).first, ' ');
    await tester.pump();
    expect(_isReady(tester), isFalse);

    await tester.enterText(find.byType(TextField).first, 'Chess 7');
    await tester.pump();
    await tester.tap(_create);
    await settle(tester);

    expect(groups.calls, ['create Chess 7||public']);
  });

  testWidgets('the sheet turns into the link of the new group', (tester) async {
    final groups = await _open(tester);
    await tester.enterText(find.byType(TextField).first, 'Chess');
    await tester.tap(find.text('Private'));
    await settle(tester);
    await tester.tap(_create);
    await settle(tester);

    expect(groups.calls, ['create Chess||private']);
    expect(find.byType(CreateGroupSheet), findsOneWidget);
    expect(find.text('Create a group'), findsNothing);
    expect(find.text('Invite friends'), findsOneWidget);
    expect(find.text('numer.web.app/g/k7Qm2XpA'), findsOneWidget);
    expect(find.byTooltip('Replace link'), findsOneWidget);
  });

  testWidgets('a failure keeps the form', (tester) async {
    final groups = await _open(tester);
    groups.failure = StateError('internal');
    await tester.enterText(find.byType(TextField).first, 'Chess');
    await tester.pump();
    await tester.tap(_create);
    await settle(tester);

    expect(find.text('Could not create the group. Try again.'), findsOneWidget);
    expect(find.text('Chess'), findsOneWidget);
    expect(_isReady(tester), isTrue);

    groups.failure = null;
    await tester.tap(_create);
    await settle(tester);
    // the lost first try and this one are the same group
    expect(groups.createdIds, ['new1', 'new1']);
  });

  testWidgets('only the active field stays while typing', (tester) async {
    await _open(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.tap(find.byType(TextField).first);
    await settle(tester);

    expect(find.textContaining('Group name  '), findsOneWidget);
    expect(find.textContaining('Description  '), findsNothing);
    expect(find.text('Public'), findsNothing);
    await tester.tap(find.text('Done'));
    await settle(tester);
    expect(find.textContaining('Description  '), findsOneWidget);
  });
}
