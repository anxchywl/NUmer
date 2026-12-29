import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/links/invite_inbox.dart';
import 'package:numer_app/core/links/link_receiver.dart';
import 'package:numer_app/core/links/telegram_inbox.dart';

const _code = 'aB0123456789abcdefgh_-';

void main() {
  test('only the complete Telegram app link carries an offer', () {
    expect(telegramCodeIn('numer://t/$_code'), _code);
    for (final other in [
      'https://t/$_code',
      'numer://g/$_code',
      'numer://t/$_code?x',
      'numer://t/$_code/',
      'numer://t/${_code}a',
      'numer://t/${_code.substring(1)}',
      'numer://t/${_code.replaceFirst('-', '+')}',
      'numer://t/../$_code',
      _code,
    ]) {
      expect(telegramCodeIn(other), isNull, reason: other);
    }
  });

  test('only the last offer waits and only for its account', () {
    final inbox = TelegramInbox();
    inbox.add('old');
    inbox.add('new');
    inbox.accountChanged(null, 'first');
    inbox.accountChanged('first', null);
    inbox.accountChanged(null, 'first');
    expect(inbox.take(), 'new');
    expect(inbox.take(), isNull);
    inbox.add('private');
    inbox.accountChanged('first', null);
    inbox.accountChanged(null, 'second');
    expect(inbox.hasPending, isFalse);
    inbox.add('before');
    inbox.accountChanged('second', null);
    inbox.add('after');
    inbox.accountChanged(null, 'third');
    expect(inbox.take(), 'after');
  });

  testWidgets('startup and warm links keep invites separate', (tester) async {
    tester.platformDispatcher.defaultRouteNameTestValue = 'numer://t/$_code';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
    addTearDown(() => LinkReceiver.stop(tester.binding));
    addTearDown(TelegramInbox.instance.clear);
    addTearDown(InviteInbox.instance.clear);
    LinkReceiver.start(tester.binding);
    expect(TelegramInbox.instance.take(), _code);
    await tester.binding.handlePushRoute('numer://g/k7Qm2XpA');
    await tester.binding.handlePushRoute('numer://t/$_code');
    expect(InviteInbox.instance.take(), 'k7Qm2XpA');
    expect(TelegramInbox.instance.take(), _code);
  });

  test('both platforms register the scheme and Android accepts both hosts', () {
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    for (final host in ['g', 't']) {
      expect(manifest, contains('android:scheme="numer" android:host="$host"'));
    }
    expect(
      File('ios/Runner/Info.plist').readAsStringSync(),
      contains('<string>numer</string>'),
    );
  });
}
