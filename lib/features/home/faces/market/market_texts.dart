import 'package:intl/intl.dart';
import 'package:muto_feature/muto_feature.dart';
import 'package:numer_app/l10n/app_localizations.dart';

extension MarketTexts on AppLocalizations {
  // the amount and the sign after it, or a word where there is no amount
  (String, String) priceParts(MutoOffer offer) {
    final amount = offer.amount;
    if (amount == null || amount == 0) {
      return (
        offer.kind == ListingKind.exchange ? homeMarketSwap : homeMarketFree,
        '',
      );
    }
    final figure = NumberFormat.decimalPattern(localeName).format(amount);
    return offer.currency == Currency.usd ? ('\$$figure', '') : (figure, '₸');
  }

  String price(MutoOffer offer) {
    final (figure, unit) = priceParts(offer);
    return '$figure $unit'.trim();
  }
}
