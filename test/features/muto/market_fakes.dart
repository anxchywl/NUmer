import 'dart:async';

import 'package:flutter/widgets.dart' show ImageProvider;
import 'package:muto_feature/muto_feature.dart';
import 'package:numer_app/features/muto/muto.dart';
import 'package:shared_preferences/shared_preferences.dart';

MutoOffer offer(String id, [num amount = 4000]) => MutoOffer(
  id: id,
  title: 'Item $id',
  kind: ListingKind.sale,
  amount: amount,
  currency: Currency.kzt,
  photo: const ImageRef(id: 'photo', version: '1'),
);

class FakeMarket implements MarketSource {
  FakeMarket(this.pages, {this.saved = const {}});

  List<List<String>> pages;
  Set<String> saved;
  bool isOffline = false;
  Completer<void>? gate;
  ImageProvider? photo;
  final asked = <String?>[];
  final kept = <String>[];

  @override
  Future<MutoOfferPage> offers({String? after}) async {
    asked.add(after);
    await gate?.future;
    if (isOffline) throw const NetworkFailure();
    final page = after == null ? 0 : int.parse(after);
    return MutoOfferPage([
      for (final id in pages[page]) offer(id),
    ], next: page + 1 < pages.length ? '${page + 1}' : null);
  }

  @override
  Future<Set<String>> savedIds() async {
    if (isOffline) throw const NetworkFailure();
    return saved;
  }

  @override
  Future<void> save(String id) async {
    await null;
    if (isOffline) throw const NetworkFailure();
    kept.add(id);
  }

  @override
  ImageProvider? photoOf(MutoOffer offer) => photo;

  @override
  void close() {}
}

Future<MarketDeck> marketDeck(
  FakeMarket? market, {
  bool Function(String uid)? isCurrent,
  DateTime Function() now = DateTime.now,
}) async => MarketDeck(
  await SharedPreferences.getInstance(),
  connect: (_) => market,
  isCurrent: isCurrent ?? (_) => true,
  now: now,
);
