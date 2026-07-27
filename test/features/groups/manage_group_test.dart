import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide group;
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/groups/widgets/group_button.dart';

import 'groups_harness.dart';

Finder _tooltip(String text) => find.byWidgetPredicate(
  (widget) => widget is Tooltip && widget.message == text,
);

// opens over the tab, so closing it leaves something behind
Future<FakeAuth> _open(WidgetTester tester, FakeGroups groups) async {
  final auth = await pumpGroups(
    tester,
    groups,
    size: const Size(390, 1600),
    home: Builder(
      builder: (context) => TextButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const ManageGroupScreen(groupId: 'g1'),
          ),
        ),
        child: const Text('under'),
      ),
    ),
  );
  await tester.tap(find.text('under'));
  await settle(tester);
  return auth;
}

FakeGroups _group({
  GroupRole role = GroupRole.admin,
  String owner = 'me',
  GroupVisibility visibility = GroupVisibility.private,
}) => FakeGroups()
  ..own.value = membership(role: role)
  ..theGroup.value = aGroup(createdBy: owner, visibility: visibility)
  ..people.value = [
    groupMember('me', role),
    groupMember('aru', GroupRole.admin),
    groupMember('tim'),
  ];

final _name = find.byType(TextField).first;
final _save = find.widgetWithText(GroupButton, 'Save changes');

bool _isSavable(WidgetTester tester) =>
    tester.widget<GroupButton>(_save).onTap != null;

void main() {
  testWidgets('saving waits for a change and sends it', (tester) async {
    final groups = _group();
    await _open(tester, groups);
    expect(_isSavable(tester), isFalse);

    await tester.enterText(_name, 'New name!');
    await tester.pump();
    await tester.tap(_save);
    await settle(tester);

    expect(groups.calls, ['update New name|Calculus II together|private|null']);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('an empty name and a short code are refused in place', (
    tester,
  ) async {
    final groups = _group();
    await _open(tester, groups);
    await tester.enterText(_name, '  ');
    await tester.enterText(find.byType(TextField).last, 'ABC');
    await tester.pump();
    await tester.tap(_save);
    await settle(tester);

    expect(groups.calls, isEmpty);
    expect(find.text('Enter a name for your group'), findsOneWidget);
    expect(find.textContaining('8'), findsWidgets);

    await tester.enterText(_name, 'Name');
    await tester.pump();
    expect(find.text('Enter a name for your group'), findsNothing);
  });

  testWidgets('an old short code stays while it is not edited', (tester) async {
    final groups = _group()..code = 'ABC1';
    await _open(tester, groups);
    await tester.enterText(_name, 'Renamed');
    await tester.pump();
    await tester.tap(_save);
    await settle(tester);

    expect(groups.calls, ['update Renamed|Calculus II together|private|null']);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a code that could not be read does not block a rename', (
    tester,
  ) async {
    final groups = _group()..code = null;
    await _open(tester, groups);
    await tester.enterText(_name, 'Renamed');
    await tester.pump();
    await tester.tap(_save);
    await settle(tester);

    expect(groups.calls, ['update Renamed|Calculus II together|private|null']);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('going private needs a code', (tester) async {
    final groups = _group(visibility: GroupVisibility.public);
    await _open(tester, groups);
    await tester.tap(find.text('Private'));
    await settle(tester);
    await tester.tap(_save);
    await settle(tester);
    expect(groups.calls, isEmpty);

    await tester.enterText(find.byType(TextField).last, 'NEWCODE1');
    await tester.pump();
    await tester.tap(_save);
    await settle(tester);
    expect(groups.calls, [
      'update Calc study squad|Calculus II together|private|NEWCODE1',
    ]);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a rename from elsewhere shows, an edit here stays', (
    tester,
  ) async {
    final groups = _group();
    await _open(tester, groups);
    await tester.enterText(find.byType(TextField).at(1), 'Mine');
    groups.theGroup.value = aGroup(name: 'Theirs', description: 'Theirs too');
    await settle(tester);

    expect(find.text('Theirs'), findsOneWidget);
    expect(find.text('Mine'), findsOneWidget);
  });

  testWidgets('the owner changes roles and removes after a question', (
    tester,
  ) async {
    final groups = _group();
    await _open(tester, groups);

    await tester.tap(find.byIcon(Icons.arrow_downward));
    await tester.pump(const Duration(seconds: 6));
    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pump(const Duration(seconds: 6));
    await tester.tap(find.byIcon(Icons.remove_circle_outline).last);
    await settle(tester);
    expect(groups.calls, ['demote aru', 'promote tim']);
    await tester.tap(find.text('Remove'));
    await settle(tester);

    expect(groups.calls.last, 'remove tim');
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('an admin removes plain members only and may leave', (
    tester,
  ) async {
    final groups = _group(owner: 'aru');
    await _open(tester, groups);

    expect(find.byIcon(Icons.arrow_upward), findsNothing);
    expect(find.byIcon(Icons.remove_circle_outline), findsOneWidget);
    expect(find.text('You (admin)'), findsOneWidget);

    await tester.tap(_tooltip('Leave group'));
    await settle(tester);
    await tester.tap(find.text('Leave'));
    await settle(tester);
    expect(groups.calls, ['leave']);
    expect(find.byType(ManageGroupScreen), findsNothing);
    expect(find.text('under'), findsOneWidget);
  });

  testWidgets('a member reads the settings but never the code', (tester) async {
    final groups = _group(role: GroupRole.member, owner: 'aru');
    await _open(tester, groups);

    expect(tester.widget<TextField>(_name).enabled, isFalse);
    expect(find.text('Group code'), findsNothing);
    expect(find.byIcon(Icons.remove_circle_outline), findsNothing);
    expect(_isSavable(tester), isFalse);
  });

  testWidgets('deleting keeps the page until it is done, then closes it', (
    tester,
  ) async {
    final groups = _group()..answer = Completer();
    await _open(tester, groups);
    await tester.tap(_tooltip('Delete group'));
    await settle(tester);
    await tester.tap(find.text('Delete'));
    await settle(tester);

    groups.own.value = null;
    groups.theGroup.value = null;
    await settle(tester);
    expect(find.text('Group name'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    groups.answer!.complete();
    await settle(tester);
    expect(find.text('under'), findsOneWidget);
    expect(find.byType(ManageGroupScreen), findsNothing);
  });

  testWidgets('a failed delete says so and gives the button back', (
    tester,
  ) async {
    final groups = _group()..failure = StateError('internal');
    await _open(tester, groups);
    await tester.tap(_tooltip('Delete group'));
    await settle(tester);
    await tester.tap(find.text('Delete'));
    await settle(tester);

    expect(find.text('Could not delete the group. Try again.'), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a delete that fails here but happened there shows the truth', (
    tester,
  ) async {
    final groups = _group()
      ..answer = Completer()
      ..failure = StateError('deadline');
    await _open(tester, groups);
    await tester.tap(_tooltip('Delete group'));
    await settle(tester);
    await tester.tap(find.text('Delete'));
    await settle(tester);
    groups.theGroup.value = null;
    groups.own.value = null;
    await settle(tester);
    expect(find.byType(TextField), findsWidgets);

    groups.answer!.complete();
    await settle(tester);
    expect(find.byType(TextField), findsNothing);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a removed member is told so when the group is refused', (
    tester,
  ) async {
    final groups = _group(role: GroupRole.member, owner: 'aru')
      ..theGroup.error = StateError('permission-denied')
      ..own.value = null;
    await _open(tester, groups);

    expect(find.text('Retry'), findsNothing);
    expect(find.textContaining('no longer'), findsOneWidget);
  });

  testWidgets('a group that goes away while open says so', (tester) async {
    final groups = _group(owner: 'aru');
    await _open(tester, groups);
    groups.theGroup.value = null;
    await settle(tester);
    expect(find.byType(TextField), findsNothing);

    groups.own.value = null;
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(BackButton), findsOneWidget);
  });

  testWidgets('signing out while it is open does not crash', (tester) async {
    final auth = await _open(tester, _group());
    auth.switchTo(null);
    await settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('a failed load can be tried again', (tester) async {
    final groups = _group()..theGroup.error = StateError('offline');
    await _open(tester, groups);
    groups.theGroup.error = null;
    await tester.tap(find.text('Retry'));
    await settle(tester);

    expect(find.text('Group name'), findsOneWidget);
  });
}
