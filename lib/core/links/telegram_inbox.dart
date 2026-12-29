import 'link_inbox.dart';

class TelegramInbox extends LinkInbox {
  static final instance = TelegramInbox();
}

final _telegramLink = RegExp(r'^numer://t/([A-Za-z0-9_-]{22})$');

String? telegramCodeIn(String link) => _telegramLink.firstMatch(link)?.group(1);
