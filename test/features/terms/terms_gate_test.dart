import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/core/data/sync/user_sync.dart';
import 'package:numer_app/features/terms/terms.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _inside = 'inside the app';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory directory;
  var accepted = 0;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    directory = await Directory.systemTemp.createTemp('terms_gate');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => directory.path,
        );
  });

  tearDownAll(() async {
    await Storage.closeForSignOut();
    await directory.delete(recursive: true);
  });

  setUp(() {
    accepted = 0;
  });

  Future<void> open(WidgetTester tester, String uid) =>
      tester.runAsync(() => Storage.configureForUser(uid));

  Future<void> pumpGate(
    WidgetTester tester,
    String uid, {
    Map<String, dynamic> profile = const {},
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NumerTheme.build(
          seed: Colors.indigo,
          brightness: Brightness.light,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: TermsGate(
          key: UniqueKey(),
          uid: uid,
          profile: profile,
          onAccepted: () => accepted++,
          onSignOut: () {},
          child: const Text(_inside),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapAccept(WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(FilledButton, 'Accept'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
  }

  testWidgets('a new account must accept before it gets in', (tester) async {
    await open(tester, 'new');
    await pumpGate(tester, 'new');

    expect(find.text(_inside), findsNothing);
    expect(find.text('Terms of use'), findsOneWidget);
    expect(
      find.text(
        'By continuing, you agree to the terms of use and the privacy policy.',
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(find.byType(FilledButton), findsOneWidget);
  });

  testWidgets('the terms can be read before accepting', (tester) async {
    await open(tester, 'reader');
    await pumpGate(tester, 'reader');

    await tester.runAsync(() async {
      await tester.tapOnText(find.textRange.ofSubstring('terms of use'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();

    expect(find.text('Reporting and blocking'), findsOneWidget);
    expect(find.textContaining('<'), findsNothing);
  });

  testWidgets('an existing account accepts once, across a restart', (
    tester,
  ) async {
    await open(tester, 'existing');
    await pumpGate(tester, 'existing', profile: {'profileComplete': true});

    await tapAccept(tester);

    expect(accepted, 1);
    expect(find.text(_inside), findsOneWidget);
    final saved = LocalDatabase.instance.userDocOrNull!;
    expect(saved.termsVersion, currentTermsVersion);
    expect(saved.termsAcceptedAtMs, isNotNull);
    expect(saved.dirty, isTrue);

    await tester.runAsync(Storage.closeForSignOut);
    await open(tester, 'existing');
    await pumpGate(tester, 'existing');

    expect(find.text(_inside), findsOneWidget);
    final reopened = LocalDatabase.instance.userDocOrNull!;
    expect(reopened.termsAcceptedAtMs, saved.termsAcceptedAtMs);
  });

  testWidgets('another account on the device still has to accept', (
    tester,
  ) async {
    await open(tester, 'first');
    await pumpGate(tester, 'first');
    await tapAccept(tester);

    await open(tester, 'second');
    await pumpGate(tester, 'second');

    expect(find.text(_inside), findsNothing);
  });

  testWidgets('an acceptance synced from another device is enough', (
    tester,
  ) async {
    await open(tester, 'synced');
    await pumpGate(
      tester,
      'synced',
      profile: {'termsVersion': currentTermsVersion},
    );

    expect(find.text(_inside), findsOneWidget);
  });

  testWidgets('an older accepted version asks again', (tester) async {
    await open(tester, 'outdated');
    await pumpGate(
      tester,
      'outdated',
      profile: {'termsVersion': currentTermsVersion - 1},
    );

    expect(find.text(_inside), findsNothing);
  });

  test('the acceptance goes to the server and comes back', () async {
    await Storage.configureForUser('round-trip');
    await acceptCurrentTerms('round-trip');
    final sent = LocalDatabase.instance.userDocOrNull!;
    final payload = userToRemote(sent);

    await Storage.configureForUser('other-device');
    final pulled = LocalDatabase.instance.ensureUserDoc();
    applyRemoteUserFields(pulled, payload, updatedAtMs: 1);

    expect(pulled.termsVersion, currentTermsVersion);
    expect(pulled.termsAcceptedAtMs, sent.termsAcceptedAtMs);
  });

  test('a remote doc without an acceptance keeps the local one', () async {
    await Storage.configureForUser('keeps');
    await acceptCurrentTerms('keeps');
    final doc = LocalDatabase.instance.userDocOrNull!;

    applyRemoteUserFields(doc, {}, updatedAtMs: 1);

    expect(doc.termsVersion, currentTermsVersion);
    expect(doc.termsAcceptedAtMs, isNotNull);
  });

  test('an answer for another account is not saved', () async {
    await Storage.configureForUser('signed-in-now');

    await acceptCurrentTerms('left-already');

    expect(LocalDatabase.instance.userDocOrNull?.termsVersion, isNull);
    expect(userPushFlags(LocalDatabase.instance).stampsTerms, isFalse);
  });

  test('only a new acceptance asks for a server time', () async {
    await Storage.configureForUser('stamped');
    final db = LocalDatabase.instance;
    await acceptCurrentTerms('stamped');
    final doc = db.userDocOrNull!;

    final flags = userPushFlags(db);
    final first = userToRemote(doc, flags: flags);
    await clearUserPushFlags(db, flags);
    final later = userToRemote(doc, flags: userPushFlags(db));

    expect(first['termsAcceptedServerAt'], isA<FieldValue>());
    expect(later.containsKey('termsAcceptedServerAt'), isFalse);
    expect(later['termsAcceptedAt'], first['termsAcceptedAt']);
  });

  test('a doc that never accepted pushes no terms fields', () async {
    await Storage.configureForUser('never');

    final payload = userToRemote(LocalDatabase.instance.ensureUserDoc());

    expect(payload.containsKey('termsVersion'), isFalse);
    expect(payload.containsKey('termsAcceptedAt'), isFalse);
  });
}
