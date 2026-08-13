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
Future<FakeAuth> _open(
  WidgetTester tester,
  FakeGroups groups, {
  FakeInvites? invites,
}) async {
  final auth = await pumpGroups(
    tester,
    groups,
    size: const Size(390, 1600),
    invites: invites,
    home: Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const ManageGroupScreen(groupId: 'g1'),
            ),
          ),
          child: const Text('under'),
        ),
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

    expect(groups.calls, ['update New name|Calculus II together|private']);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('an empty name is refused in place', (tester) async {
    final groups = _group();
    await _open(tester, groups);
    await tester.enterText(_name, '  ');
    await tester.pump();
    await tester.tap(_save);
    await settle(tester);

    expect(groups.calls, isEmpty);
    expect(find.text('Enter a name for your group'), findsOneWidget);

    await tester.enterText(_name, 'Name');
    await tester.pump();
    expect(find.text('Enter a name for your group'), findsNothing);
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
    expect(find.text('You left Calc study squad'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('leaving says how to come back', (tester) async {
    for (final (visibility, note) in [
      (GroupVisibility.private, 'You will need an invite to come back.'),
      (GroupVisibility.public, 'You can join again at any time.'),
    ]) {
      await _open(tester, _group(owner: 'aru', visibility: visibility));
      await tester.tap(_tooltip('Leave group'));
      await settle(tester);
      expect(find.text(note), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('removing somebody closes the link they know first', (
    tester,
  ) async {
    final groups = _group();
    final invites = FakeInvites()..answer = Completer();
    await _open(tester, groups, invites: invites);
    Future<void> remove() async {
      await tester.tap(find.byIcon(Icons.remove_circle_outline).last);
      await settle(tester);
      expect(find.textContaining('link will be replaced'), findsOneWidget);
      await tester.tap(find.text('Remove'));
      await settle(tester);
    }

    await remove();
    expect(invites.calls, ['replace']);
    expect(groups.calls, isEmpty);
    invites.answer!.complete();
    await settle(tester);
    expect(groups.calls, ['remove tim']);
    await tester.pump(const Duration(seconds: 6));

    invites.failure = Exception('offline');
    await remove();
    expect(groups.calls, ['remove tim']);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a member reads the settings and cannot invite', (tester) async {
    final groups = _group(role: GroupRole.member, owner: 'aru');
    await _open(tester, groups);

    expect(tester.widget<TextField>(_name).enabled, isFalse);
    expect(find.text('Invite friends'), findsNothing);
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
    await tester.pump(const Duration(seconds: 6));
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
