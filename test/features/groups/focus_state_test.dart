import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide group;
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/groups/widgets/find_group_sheet.dart';
import 'package:numer_app/features/groups/widgets/public_group_row.dart';
import 'package:numer_app/shared/widgets/mode_switch.dart';
import 'package:numer_app/shared/widgets/sheet_bar.dart';

import '../../shared/sheet_focus_harness.dart';
import 'groups_harness.dart';

const _screen = 844.0;
const _keyboard = 336.0;

Future<void> _typeIn(WidgetTester tester, Finder field) async {
  await tester.tap(field);
  await tester.pump();
  tester.view.viewInsets = const FakeViewPadding(bottom: _keyboard);
  await settle(tester);
}

Future<double> _find(WidgetTester tester, int count) async {
  final groups = FakeGroups()
    ..memberships.value = []
    ..publicGroups.value = [
      for (var i = 0; i < count; i++)
        aGroup(id: '$i', name: 'Group $i', visibility: GroupVisibility.public),
    ];
  await pumpGroups(tester, groups);
  await tester.tap(find.text('Find a group'));
  await settle(tester);
  return tester.getSize(find.byType(BottomSheet)).height;
}

void main() {
  testWidgets('finding is as high as its groups', (tester) async {
    final one = await _find(tester, 1);
    expect(one, lessThan(_screen * 0.4));
    expect(find.byType(PublicGroupRow), findsOneWidget);
  });

  testWidgets('many groups take half the screen at most', (tester) async {
    final many = await _find(tester, 30);
    expect(many, closeTo(_screen / 2, 1));
  });

  testWidgets('searching leaves the field and done', (tester) async {
    await _find(tester, 3);
    final sheet = find.byType(FindGroupSheet);
    final field = find.descendant(of: sheet, matching: find.byType(TextField));

    final create = tester.getRect(find.text('Create group'));
    await _typeIn(tester, field);
    expect(tester.getRect(find.text('Create group')), create);
    expect(find.byType(SheetBar), findsNothing);
    expect(find.byType(PublicGroupRow), findsNothing);
    expectAboveKeyboard(tester, field);
    expectAboveKeyboard(tester, find.widgetWithText(FilledButton, 'Done'));

    await tapDone(tester);
    expect(find.byType(SheetBar), findsOneWidget);
    expect(find.byType(PublicGroupRow), findsNWidgets(3));
  });

  testWidgets('naming a group leaves the field and done', (tester) async {
    final groups = FakeGroups()
      ..own.value = membership(role: GroupRole.admin)
      ..people.value = [groupMember('me', GroupRole.admin), groupMember('tim')];
    await pumpGroups(
      tester,
      groups,
      home: const ManageGroupScreen(groupId: 'g1'),
    );
    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(2));

    await _typeIn(tester, fields.first);
    expect(fields, findsOneWidget);
    expect(find.byType(ModeSwitch), findsNothing);
    expect(find.text('Timur'), findsNothing);
    expectAboveKeyboard(tester, find.widgetWithText(FilledButton, 'Done'));

    await tapDone(tester);
    expect(fields, findsNWidgets(2));
    expect(find.byType(ModeSwitch), findsOneWidget);
    expect(find.text('Timur'), findsOneWidget);
  });
}
