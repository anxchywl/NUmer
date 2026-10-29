import 'package:flutter/widgets.dart' show ImageProvider;
import 'package:muto_feature/muto_feature.dart';

import 'package:numer_app/core/identity/module_session.dart';

// what the widget asks of the marketplace
abstract interface class MarketSource {
  Future<MutoOfferPage> offers({String? after});

  Future<Set<String>> savedIds();

  Future<void> save(String id);

  // null for a listing without a photo
  ImageProvider? photoOf(MutoOffer offer);

  void close();
}

class MutoMarketSource implements MarketSource {
  MutoMarketSource(ModuleSession session, String uid, Uri baseUrl)
    : _account = MutoAccount(
        baseUri: baseUrl,
        session: MutoHostSession(
          idToken: session.idTokenFor(uid),
          accountId: uid,
          onSessionExpired: () => session.renewFor(uid),
        ),
      );

  final MutoAccount _account;

  @override
  Future<MutoOfferPage> offers({String? after}) =>
      _account.offers(after: after);

  @override
  Future<Set<String>> savedIds() => _account.savedIds();

  @override
  Future<void> save(String id) => _account.save(id);

  @override
  ImageProvider? photoOf(MutoOffer offer) => _account.photoOf(offer);

  @override
  void close() => _account.dispose();
}
