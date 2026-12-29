import 'package:flutter/widgets.dart';

import 'invite_inbox.dart';
import 'invite_link.dart';
import 'telegram_inbox.dart';

// from the first frame on, because ios hands over the link before the app is ready
class LinkReceiver with WidgetsBindingObserver {
  LinkReceiver._();

  static LinkReceiver? _started;

  static void start(WidgetsBinding binding) {
    if (_started != null) return;
    final receiver = _started = LinkReceiver._();
    binding.addObserver(receiver);
    // android starts the app on the link itself
    receiver._receive(binding.platformDispatcher.defaultRouteName);
  }

  // for tests, the app listens as long as it runs
  static void stop(WidgetsBinding binding) {
    if (_started case final started?) binding.removeObserver(started);
    _started = null;
  }

  // a navigator would look for a page of that name
  @override
  Future<bool> didPushRouteInformation(
    RouteInformation routeInformation,
  ) async {
    _receive('${routeInformation.uri}');
    return true;
  }

  void _receive(String link) {
    final code = telegramCodeIn(link);
    if (code != null) return TelegramInbox.instance.add(code);
    final token = inviteTokenIn(link);
    if (token != null) InviteInbox.instance.add(token);
  }
}
