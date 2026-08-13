import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/links/invite_inbox.dart';
import 'package:numer_app/core/links/invite_link.dart';

void main() {
  test('a link reads back as its token', () {
    expect('${inviteUri('k7Qm2XpA')}', 'https://numer.web.app/g/k7Qm2XpA');
    expect(inviteTokenIn('${inviteUri('k7Qm2XpA')}'), 'k7Qm2XpA');
    expect(inviteTokenIn(inviteText('k7Qm2XpA')), 'k7Qm2XpA');
  });

  test('a link is found the ways people pass it on', () {
    for (final text in [
      ' https://numer.web.app/g/k7Qm2XpA\n',
      'http://numer.web.app/g/k7Qm2XpA/',
      'HTTPS://Numer.Web.App/g/k7Qm2XpA',
      'https://numer.web.app/g/k7Qm2XpA?utm=1',
      'join us: numer.web.app/g/k7Qm2XpA.',
      'numer://g/k7Qm2XpA',
    ]) {
      expect(inviteTokenIn(text), 'k7Qm2XpA', reason: text);
    }
  });

  test('anything else is no invite', () {
    for (final text in [
      '',
      '/',
      'k7Qm2XpA',
      'https://numer.web.app/g/',
      'https://numer.web.app/g/short',
      'https://numer.web.app/g/k7Qm2XpAA',
      'https://evil.com/g/k7Qm2XpA',
      'https://evilnumer.web.app/g/k7Qm2XpA',
      'https://numer.web.app.evil.com/g/k7Qm2XpA',
      'https://evil.com/numer.web.app/g/k7Qm2XpA',
      'numer://other/k7Qm2XpA',
    ]) {
      expect(inviteTokenIn(text), isNull, reason: text);
    }
  });

  test('the inbox keeps the latest and gives it once', () {
    final inbox = InviteInbox();
    var changes = 0;
    inbox.addListener(() => changes++);
    inbox
      ..add('one')
      ..add('two');
    expect(changes, 2);
    expect(inbox.take(), 'two');
    expect(inbox.hasPending, isFalse);
    expect(inbox.take(), isNull);
  });

  test('every place that names the address names the same one', () {
    String read(String path) => File(path).readAsStringSync();
    expect(
      read('ios/Runner/Runner.entitlements'),
      contains('applinks:$inviteHost<'),
    );
    expect(
      read('android/app/src/main/AndroidManifest.xml'),
      contains('android:host="$inviteHost"'),
    );
    expect(read('hosting/public/index.html'), contains('//$inviteHost/'));
    final firebase = jsonDecode(read('firebase.json')) as Map<String, dynamic>;
    final hosting = firebase['hosting'] as Map<String, dynamic>;
    expect('${hosting['site']}.web.app', inviteHost);
  });
}
