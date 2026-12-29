import 'package:events_feature/events_host.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/l10n/app_localizations.dart';

class TelegramLinks extends ChangeNotifier {
  TelegramLinks(this._prefs);

  final SharedPreferences _prefs;

  static String _key(String uid) => 'events_telegram_v1_$uid';

  // older servers can report a link without a name
  TelegramState? of(String uid) {
    final names = _prefs.getStringList(_key(uid));
    if (names == null) return null;
    return TelegramState(isLinked: names.isNotEmpty, name: names.firstOrNull);
  }

  Future<void> remember(String uid, TelegramState state) async {
    final written = _prefs.setStringList(_key(uid), [
      if (state.isLinked) state.name ?? '',
    ]);
    notifyListeners();
    await written;
  }
}

bool watchTelegramVisible(BuildContext context, String uid) {
  final config = context.watch<AppConfigService>();
  return config.isModuleVisible('events', uid) &&
      config.moduleBaseUrl('events') != null;
}

String linkedName(TelegramState state, AppLocalizations words) {
  final name = state.name;
  return name == null || name.isEmpty ? words.telegramLinked : name;
}

String watchTelegramLabel(BuildContext context, String uid) {
  final state = context.watch<TelegramLinks>().of(uid);
  if (state == null) return '';
  final words = AppLocalizations.of(context)!;
  return state.isLinked ? linkedName(state, words) : words.telegramLink;
}
