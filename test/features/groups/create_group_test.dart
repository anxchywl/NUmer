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

    expect(groups.calls, ['create Chess 7||public|null']);
    expect(find.byType(CreateGroupScreen), findsNothing);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a private group needs a code of eight', (tester) async {
    final groups = await _open(tester);
    await tester.enterText(find.byType(TextField).first, 'Chess');
    await tester.tap(find.text('Private'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).last, 'ABC1');
    await tester.tap(_create);
    await settle(tester);
    expect(groups.calls, isEmpty);

    await tester.enterText(find.byType(TextField).last, 'ABC12345');
    await tester.tap(_create);
    await settle(tester);
    expect(groups.calls, ['create Chess||private|ABC12345']);
    await tester.pump(const Duration(seconds: 6));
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
