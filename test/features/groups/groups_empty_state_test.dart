import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/groups/widgets/group_button.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import '../../shared/sheet_focus_harness.dart';

class _FakeState extends ChangeNotifier implements AppState {
  @override
  int get streakCount => 0;

  @override
  bool get hasStudyToday => false;

  @override
  String? get profileName => 'Aru';

  @override
  int? get profileAvatarIndex => null;

  @override
  int? get profileAvatarColorValue => null;

  @override
  Uint8List? get profileAvatarImage => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUser implements User {
  @override
  String get uid => 'u1';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SignedInAuth extends ChangeNotifier implements AuthController {
  final User _user = _FakeUser();

  @override
  User? get currentUser => _user;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeGroups implements GroupService {
  _FakeGroups({this.failPublic = false});

  bool failPublic;

  @override
  Stream<List<GroupMembership>?> watchKnownMemberships(String userId) =>
      Stream.value(const []);

  @override
  Stream<List<Group>> watchPublicGroups() =>
      failPublic ? Stream.error(StateError('offline')) : Stream.value(const []);

  @override
  Stream<List<Group>> searchGroups(String query) => Stream.value(const []);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _pump(WidgetTester tester, _FakeGroups groups) async {
  stopMotion(tester);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>(create: (_) => _FakeState()),
        ChangeNotifierProvider<AuthController>(create: (_) => _SignedInAuth()),
        Provider<GroupService>.value(value: groups),
      ],
      child: MaterialApp(
        theme: NumerTheme.build(
          seed: Colors.indigo,
          brightness: Brightness.light,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const GroupsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _find(WidgetTester tester) async {
  await tester.tap(find.text('Find a group'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('no groups shows the ways to one without a sentence', (
    tester,
  ) async {
    await _pump(tester, _FakeGroups());

    expect(find.text('No group yet'), findsNothing);
    expect(find.byType(UniversalAvatar), findsNWidgets(4));
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(GroupButton), findsOneWidget);
    final button = find.widgetWithText(GroupButton, 'Create group');
    expect(button, findsOneWidget);
    expect(
      find.descendant(of: button, matching: find.byType(Icon)),
      findsNothing,
    );
    expect(find.byIcon(Icons.groups_rounded), findsNothing);
  });

  testWidgets('a search with no match says so', (tester) async {
    await _pump(tester, _FakeGroups());
    await _find(tester);
    expect(find.text('No public groups yet'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'chess');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('No groups found'), findsOneWidget);
    expect(find.text('No public groups yet'), findsNothing);
  });

  testWidgets('a failed list offers a retry', (tester) async {
    final groups = _FakeGroups(failPublic: true);
    await _pump(tester, groups);
    await _find(tester);
    expect(find.text('Could not load groups.'), findsOneWidget);

    groups.failPublic = false;
    await tester.tap(find.widgetWithText(TextButton, 'Retry'));
    await tester.pumpAndSettle();

    expect(find.text('No public groups yet'), findsOneWidget);
  });
}
