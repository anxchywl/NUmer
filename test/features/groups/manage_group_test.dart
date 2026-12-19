import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide group;
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_ui/numer_ui.dart';

import 'groups_harness.dart';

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
  GroupRules rules = const GroupRules(),
}) => FakeGroups()
  ..own.value = membership(role: role)
  ..theGroup.value = aGroup(
    createdBy: owner,
    visibility: visibility,
    rules: rules,
  )
  ..people.value = [
    groupMember('me', role),
    groupMember('aru', GroupRole.admin),
    groupMember('tim'),
  ];

final _name = find.byType(TextField).first;
final _save = find.byTooltip('Save changes');
final _delete = find.byTooltip('Delete group');

Future<void> _hold(WidgetTester tester, String name) async {
  await tester.longPress(find.text(name));
  await settle(tester);
}

Future<void> _choose(WidgetTester tester, String action) async {
  await tester.tap(find.text(action));
  await settle(tester);
}

void main() {
  testWidgets('saving waits for a change and sends it', (tester) async {
    final groups = _group();
    await _open(tester, groups);
    expect(_save, findsNothing);

    await tester.enterText(_name, 'New name!');
    await tester.pump();
    await tester.tap(_save);
    await settle(tester);

    expect(groups.calls, ['update New name!|Calculus II together|private']);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('an empty name is refused in place', (tester) async {
    final groups = _group();
    await _open(tester, groups);
    await tester.enterText(_name, '  ');
    await settle(tester);

    expect(_save, findsNothing);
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

    await _hold(tester, 'Aruzhan');
    await _choose(tester, 'Remove admin');
    await tester.pump(const Duration(seconds: 6));
    // a tap opens the same menu
    await tester.tap(find.text('Timur'));
    await settle(tester);
    await _choose(tester, 'Make admin');
    await tester.pump(const Duration(seconds: 6));
    await _hold(tester, 'Timur');
    await _choose(tester, 'Remove member');
    expect(groups.calls, ['member aru', 'admin tim']);
    await tester.tap(find.text('Remove'));
    await settle(tester);

    expect(groups.calls.last, 'remove tim');
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('the owner sees who can be changed and gives the group away', (
    tester,
  ) async {
    final groups = _group();
    await _open(tester, groups);
    expect(find.text('Member'), findsOneWidget);
    expect(find.byIcon(Icons.keyboard_arrow_down_rounded), findsNWidgets(2));

    Iterable<double> turns() => tester
        .widgetList<AnimatedRotation>(find.byType(AnimatedRotation))
        .map((arrow) => arrow.turns);
    expect(turns(), [0, 0]);
    await tester.tap(find.text('Timur'));
    await settle(tester);
    expect(turns(), [0, 0.5]);
    await _choose(tester, 'Make owner');
    expect(turns(), [0, 0]);
    expect(find.text('You stay in the group as an admin.'), findsOneWidget);
    expect(groups.calls, isEmpty);
    await tester.tap(find.text('Make owner').last);
    await settle(tester);
    expect(groups.calls, ['owner tim']);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('the owner sets what the others may do', (tester) async {
    final groups = _group();
    await _open(tester, groups);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Visibility'), findsNothing);
    await tester.tap(find.text('Admins can edit the group'));
    await tester.tap(find.text('Members can invite'));
    await tester.tap(find.text('Nudges'));
    await settle(tester);
    await tester.tap(_save);
    await settle(tester);
    expect(groups.calls, [
      'update Calc study squad|Calculus II together|private'
          '|adminsEdit false|membersInvite true|nudges false',
    ]);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a public group does not ask who may invite', (tester) async {
    await _open(tester, _group());
    expect(find.text('Members can invite'), findsOneWidget);
    await tester.tap(find.text('Public'));
    await settle(tester);
    expect(find.text('Members can invite'), findsNothing);
  });

  testWidgets('members who may not invite any more lose the link first', (
    tester,
  ) async {
    final groups = _group(rules: const GroupRules(membersInvite: true));
    final invites = FakeInvites()..failure = Exception('offline');
    await _open(tester, groups, invites: invites);
    await tester.tap(find.text('Members can invite'));
    await settle(tester);
    await tester.tap(_save);
    await settle(tester);
    expect(invites.calls, ['replace']);
    expect(groups.calls, isEmpty);
    await tester.pump(const Duration(seconds: 6));

    invites.failure = null;
    await tester.tap(_save);
    await settle(tester);
    expect(groups.calls.single, contains('membersInvite false'));
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('an admin reads only once the owner keeps the editing', (
    tester,
  ) async {
    final groups = _group(owner: 'aru');
    await _open(tester, groups);
    expect(tester.widget<TextField>(_name).enabled, isTrue);
    expect(find.byType(Switch), findsNothing);

    groups.theGroup.value = aGroup(
      createdBy: 'aru',
      rules: const GroupRules(adminsEdit: false),
    );
    await settle(tester);
    expect(tester.widget<TextField>(_name).enabled, isFalse);
    expect(find.byTooltip('Invite friends'), findsOneWidget);
  });

  testWidgets('a member invites to a private group once the owner allows it', (
    tester,
  ) async {
    await _open(
      tester,
      _group(
        role: GroupRole.member,
        owner: 'aru',
        rules: const GroupRules(membersInvite: true),
      ),
    );
    await tester.tap(find.byTooltip('Invite friends'));
    await settle(tester);
    expect(find.text('Share link'), findsOneWidget);
    expect(find.text('7 days'), findsNothing);
  });

  testWidgets('an admin removes plain members only and may leave', (
    tester,
  ) async {
    final groups = _group(owner: 'aru');
    await _open(tester, groups);

    expect(find.text('You (admin)'), findsOneWidget);
    for (final name in ['Aruzhan', 'Anuar S']) {
      await _hold(tester, name);
      expect(find.text('Remove member'), findsNothing, reason: name);
    }
    await _hold(tester, 'Timur');
    expect(find.text('Make admin'), findsNothing);
    expect(find.text('Remove member'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await settle(tester);
    expect(find.text('Remove member'), findsNothing);
    expect(find.text('Delete group'), findsNothing);
    expect(_delete, findsNothing);

    await tester.tap(find.text('Leave group'));
    await settle(tester);
    await tester.tap(find.text('Leave'));
    await settle(tester);
    expect(groups.calls, ['leave']);
    expect(find.byType(ManageGroupScreen), findsNothing);
    expect(find.text('under'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('leaving says how to come back', (tester) async {
    for (final (visibility, note) in [
      (GroupVisibility.private, 'You will need an invite to come back.'),
      (GroupVisibility.public, 'You can join again at any time.'),
    ]) {
      await _open(tester, _group(owner: 'aru', visibility: visibility));
      await tester.tap(find.text('Leave group'));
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
      await _hold(tester, 'Timur');
      await _choose(tester, 'Remove member');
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
    expect(find.byTooltip('Invite friends'), findsNothing);
    await _hold(tester, 'Timur');
    expect(find.text('Remove member'), findsNothing);
    expect(_save, findsNothing);
  });

  testWidgets('an owner hands the group on by leaving it', (tester) async {
    final groups = _group();
    await _open(tester, groups);
    await tester.tap(find.text('Leave group'));
    await settle(tester);
    expect(
      find.text(
        'Another admin or member becomes the owner. '
        'You will need an invite to come back.',
      ),
      findsOneWidget,
    );
    await _choose(tester, 'Leave');
    expect(groups.calls, ['leave']);
    expect(find.byType(SnackBar), findsNothing);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('an owner who is alone can only delete', (tester) async {
    final groups = _group()
      ..people.value = [groupMember('me', GroupRole.admin)];
    await _open(tester, groups);
    expect(find.text('Leave group'), findsNothing);
    expect(find.text('Delete group'), findsOneWidget);
    expect(_delete, findsNothing);

    groups.people.value = [
      groupMember('me', GroupRole.admin),
      groupMember('tim'),
    ];
    await settle(tester);
    expect(find.text('Leave group'), findsOneWidget);
    expect(find.text('Delete group'), findsNothing);
    expect(_delete, findsOneWidget);
  });

  testWidgets('leaving as the last one says the group is gone', (tester) async {
    final groups = _group()..leavesNobody = true;
    await _open(tester, groups);
    await tester.tap(find.text('Leave group'));
    await settle(tester);
    await _choose(tester, 'Leave');
    expect(find.text('Group deleted'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a member who becomes the owner gets their actions', (
    tester,
  ) async {
    final groups = _group(role: GroupRole.member, owner: 'aru');
    await _open(tester, groups);
    groups.own.value = membership();
    groups.theGroup.value = aGroup();
    groups.people.value = [
      groupMember('me', GroupRole.admin),
      groupMember('tim'),
    ];
    await settle(tester);
    expect(_delete, findsOneWidget);
    await _hold(tester, 'Timur');
    expect(find.text('Make admin'), findsOneWidget);
  });

  testWidgets('the counters stand beside the names and follow the typing', (
    tester,
  ) async {
    await _open(tester, _group());
    expect(find.text('Group name  16/32', findRichText: true), findsOneWidget);
    await tester.enterText(_name, 'Calc');
    await tester.pump();
    expect(find.text('Group name  4/32', findRichText: true), findsOneWidget);
    expect(find.text('Description  20/64', findRichText: true), findsOneWidget);
    expect(find.text('Members  (3)', findRichText: true), findsOneWidget);
  });

  for (final language in ['en', 'ru', 'kk']) {
    testWidgets('the page and its menu fit 320 wide at 1.3 in $language', (
      tester,
    ) async {
      await pumpGroups(
        tester,
        _group(),
        size: const Size(320, 1600),
        textScale: 1.3,
        language: language,
        home: const ManageGroupScreen(groupId: 'g1'),
      );
      await _hold(tester, 'Timur');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('deleting keeps the page until it is done, then closes it', (
    tester,
  ) async {
    final groups = _group()..answer = Completer();
    await _open(tester, groups);
    await tester.tap(_delete);
    await settle(tester);
    await tester.tap(find.text('Delete'));
    await settle(tester);

    groups.own.value = null;
    groups.theGroup.value = null;
    await settle(tester);
    expect(_name, findsOneWidget);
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
    await tester.tap(_delete);
    await settle(tester);
    await tester.tap(find.text('Delete'));
    await settle(tester);

    expect(find.text('Could not delete the group. Try again.'), findsOneWidget);
    expect(_delete, findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a delete that fails here but happened there shows the truth', (
    tester,
  ) async {
    final groups = _group()
      ..answer = Completer()
      ..failure = StateError('deadline');
    await _open(tester, groups);
    await tester.tap(_delete);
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

  testWidgets('a longer text of an older version is not cut', (tester) async {
    final name = 'Long ' * 9;
    final groups = _group()..theGroup.value = aGroup(name: name.trim());
    await _open(tester, groups);
    expect(find.text('Group name  44/44', findRichText: true), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(1), 'C++ & "maths"');
    await tester.pump();
    await tester.tap(_save);
    await settle(tester);

    expect(groups.calls, ['update ${name.trim()}|C++ & "maths"|private']);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a plain member creates one more group from here', (
    tester,
  ) async {
    final groups = _group(role: GroupRole.member, owner: 'aru');
    await _open(tester, groups);
    await tester.tap(find.text('Create a group'));
    await settle(tester);
    await tester.enterText(
      find
          .descendant(
            of: find.byType(CreateGroupSheet),
            matching: find.byType(TextField),
          )
          .first,
      'Chess',
    );
    await tester.pump();
    await tester.tap(find.byTooltip('Create group'));
    await settle(tester);
    expect(groups.calls, ['create Chess||public']);
    expect(find.text('Invite friends'), findsOneWidget);

    await tester.tapAt(const Offset(5, 5));
    await settle(tester);
    expect(find.byType(CreateGroupSheet), findsNothing);
    expect(find.byType(ManageGroupScreen), findsNothing);
    expect(find.text('under'), findsOneWidget);
  });

  testWidgets('the ways to one more group stand well below leaving', (
    tester,
  ) async {
    await _open(tester, _group(role: GroupRole.member, owner: 'aru'));
    final leave = tester.getRect(find.text('Leave group'));
    final other = tester.getRect(find.text('Find a group'));
    final create = tester.getRect(find.text('Create a group'));

    expect(other.top - leave.bottom, greaterThan(NumerSpace.xxxl));
    expect(create.top, greaterThan(other.bottom));
  });

  testWidgets('a closed form leaves the page where it was', (tester) async {
    await _open(tester, _group());
    await tester.tap(find.text('Create a group'));
    await settle(tester);
    await tester.tapAt(const Offset(5, 5));
    await settle(tester);
    expect(find.byType(CreateGroupSheet), findsNothing);
    expect(find.byType(ManageGroupScreen), findsOneWidget);
  });

  testWidgets(
    'a group joined from here closes the page, your own is not listed',
    (tester) async {
      final groups = _group(role: GroupRole.member, owner: 'aru')
        ..publicGroups.value = [
          aGroup(name: 'Mine'),
          aGroup(id: 'g2', name: 'Chess'),
        ];
      await _open(tester, groups);
      await tester.tap(find.text('Find a group'));
      await settle(tester);
      expect(find.text('Mine'), findsNothing);

      await tester.tap(find.text('Join'));
      await settle(tester);
      expect(groups.calls, ['join g2']);
      await tester.pump(const Duration(seconds: 1));
      await settle(tester);
      expect(find.byType(ManageGroupScreen), findsNothing);
      expect(find.text('under'), findsOneWidget);
    },
  );

  testWidgets('a failed load can be tried again', (tester) async {
    final groups = _group()..theGroup.error = StateError('offline');
    await _open(tester, groups);
    groups.theGroup.error = null;
    await tester.tap(find.text('Retry'));
    await settle(tester);

    expect(_name, findsOneWidget);
  });
}
