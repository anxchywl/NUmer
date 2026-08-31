import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide group;
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/groups/widgets/group_button.dart';

import 'groups_harness.dart';

Future<FakeGroups> _open(WidgetTester tester) async {
  final groups = FakeGroups()..memberships.value = [];
  await pumpGroups(tester, groups, size: const Size(390, 1200));
  await tester.tap(find.text('Create group'));
  await settle(tester);
  return groups;
}

final _create = find.byType(GroupButton).last;

void main() {
  testWidgets('a public group needs only a name', (tester) async {
    final groups = await _open(tester);
    await tester.tap(_create);
    await settle(tester);
    expect(groups.calls, isEmpty);
    expect(find.text('Enter a name for your group'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Chess 7');
    await tester.pump();
    expect(find.text('Enter a name for your group'), findsNothing);
    await tester.tap(_create);
    await settle(tester);

    expect(groups.calls, ['create Chess 7||public']);
    expect(find.byType(CreateGroupScreen), findsNothing);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a private group needs no code and goes on to its link', (
    tester,
  ) async {
    final groups = await _open(tester);
    expect(find.text('Anyone can find and join it.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Chess');
    await tester.tap(find.text('Private'));
    await settle(tester);
    expect(
      find.text('Only people with your invite link can join.'),
      findsOneWidget,
    );
    await tester.tap(_create);
    await settle(tester);

    expect(groups.calls, ['create Chess||private']);
    expect(find.byType(CreateGroupScreen), findsNothing);
    expect(find.text('numer.web.app/g/k7Qm2XpA'), findsOneWidget);
    expect(find.byTooltip('Replace link'), findsOneWidget);
  });

  testWidgets('a failure keeps the form', (tester) async {
    final groups = await _open(tester);
    groups.failure = StateError('internal');
    await tester.enterText(find.byType(TextField).first, 'Chess');
    await tester.tap(_create);
    await settle(tester);

    expect(find.text('Could not create the group. Try again.'), findsOneWidget);
    expect(find.text('Chess'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });
}
