import 'package:flutter/widgets.dart';
import 'package:muto_feature/muto_feature.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/l10n/app_localizations.dart';

// which ways a buyer has to reach the seller, never the number or the address itself
class MarketplaceContacts extends ChangeNotifier {
  MarketplaceContacts(this._prefs);

  final SharedPreferences _prefs;

  // signing out clears everything under this prefix
  static String _key(String uid) => 'muto_v1_${uid}_contacts';

  // null while this device has not seen them
  List<ContactMedium>? of(String uid) {
    final names = _prefs.getStringList(_key(uid));
    if (names == null) return null;
    return [
      for (final medium in ContactMedium.values)
        if (names.contains(medium.name)) medium,
    ];
  }

  Future<void> remember(String uid, List<ContactMedium> shown) async {
    final written = _prefs.setStringList(_key(uid), [
      for (final medium in shown) medium.name,
    ]);
    notifyListeners();
    await written;
  }
}

bool watchMarketplaceVisible(BuildContext context, String uid) {
  final config = context.watch<AppConfigService>();
  return config.isModuleVisible('muto', uid) &&
      config.moduleBaseUrl('muto') != null;
}

String watchMarketplaceContactsLabel(BuildContext context, String uid) {
  final l10n = AppLocalizations.of(context)!;
  final shown = context.watch<MarketplaceContacts>().of(uid);
  if (shown == null) return '';
  if (shown.isEmpty) return l10n.mutoAddContacts;
  final first = switch (shown.first) {
    ContactMedium.telegram => 'Telegram',
    ContactMedium.whatsapp => 'WhatsApp',
    ContactMedium.phone => l10n.mutoContactCalls,
    ContactMedium.email => l10n.mutoContactEmail,
  };
  return shown.length == 1 ? first : '$first +${shown.length - 1}';
}
