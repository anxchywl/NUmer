import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/muto/deck/market_deck.dart'
    show marketHiddenKey;
import 'package:numer_app/features/muto/muto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'market_fakes.dart';

String _ids(MarketDeck deck) => [for (final o in deck.offers) o.id].join();

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('nothing is read until a widget watches', () async {
    final market = FakeMarket([
      ['a'],
    ]);
    final deck = await marketDeck(market);
    await deck.refresh(force: true);
    expect(market.asked, isEmpty);
    deck.watch('u1');
    await deck.refresh();
    expect(_ids(deck), 'a');
    deck.unwatch();
    await deck.refresh(force: true);
    expect(market.asked, [null]);
  });

  test('saved ones are left out and short pages are filled up', () async {
    final market = FakeMarket(
      [
        ['a', 'b'],
        ['c'],
      ],
      saved: {'a'},
    );
    final deck = await marketDeck(market)
      ..watch('u1');
    await deck.refresh();
    expect(_ids(deck), 'bc');
    expect((deck.saved, deck.hidden), (1, 0));
  });

  test('a read is good for two minutes', () async {
    var now = DateTime(2026);
    final market = FakeMarket([
      ['a'],
    ]);
    final deck = await marketDeck(market, now: () => now)
      ..watch('u1');
    await deck.refresh();
    await deck.refresh();
    expect(market.asked, hasLength(1));
    now = now.add(const Duration(minutes: 3));
    await deck.refresh();
    expect(market.asked, hasLength(2));
  });

  test('answers count, stay away and survive a restart', () async {
    final market = FakeMarket([
      ['a', 'b', 'c'],
    ]);
    final deck = await marketDeck(market)
      ..watch('u1');
    await deck.refresh();
    deck.hide(offer('a'));
    deck.hide(offer('a'));
    await deck.save(offer('b'));
    expect(market.kept, ['b']);
    expect((_ids(deck), deck.saved, deck.hidden), ('c', 1, 1));
    // the server has not caught up yet
    await deck.refresh(force: true);
    expect((_ids(deck), deck.saved), ('c', 1));

    final next = await marketDeck(market)
      ..watch('u1');
    expect((_ids(next), next.saved, next.hidden), ('c', 1, 1));
    expect(next.isLoaded, isTrue);
    next.watch('u2');
    expect((_ids(next), next.saved, next.hidden), ('', 0, 0));
  });

  test('a hidden listing returns after thirty days', () async {
    SharedPreferences.setMockInitialValues({
      marketHiddenKey('u1'): ['a'],
    });
    var now = DateTime(2026);
    final market = FakeMarket([
      ['a', 'b', 'c'],
    ]);
    Future<MarketDeck> open() async {
      final deck = await marketDeck(market, now: () => now)
        ..watch('u1');
      await deck.refresh();
      return deck;
    }

    // one kept by an older version has no date and counts from its first reading
    final deck = await open();
    expect((_ids(deck), deck.hidden), ('bc', 1));
    now = DateTime(2026, 1, 20);
    deck.hide(offer('b'));
    now = DateTime(2026, 1, 30);
    expect(_ids(await open()), 'c');
    now = DateTime(2026, 2);
    await deck.refresh();
    expect((_ids(deck), deck.hidden), ('ac', 1));
    expect(_ids(await open()), 'ac');
    now = DateTime(2026, 2, 20);
    expect(_ids(await open()), 'abc');
  });

  test('a card that could not be saved comes back', () async {
    final market = FakeMarket([
      ['a', 'b'],
    ]);
    final deck = await marketDeck(market)
      ..watch('u1');
    await deck.refresh();
    market.isOffline = true;
    final saving = deck.save(offer('a'));
    expect((_ids(deck), deck.saved), ('b', 1));
    await saving;
    expect((_ids(deck), deck.saved), ('ab', 0));
    await deck.refresh(force: true);
    expect(deck.hasFailed, isTrue);
    expect(_ids(deck), 'ab');
  });

  test('a deck that runs low reads on', () async {
    final market = FakeMarket([
      [for (var i = 0; i < 9; i++) 'a$i'],
      ['b'],
    ]);
    final deck = await marketDeck(market)
      ..watch('u1');
    await deck.refresh();
    expect(deck.offers, hasLength(9));
    for (var i = 0; i < 6; i++) {
      deck.hide(offer('a$i'));
    }
    await pumpEventQueue();
    expect(market.asked, [null, '1']);
    expect(_ids(deck), 'a6a7a8b');
  });

  test('an answer for an account that left writes nothing', () async {
    var isCurrent = true;
    final market = FakeMarket([
      ['a'],
    ])..gate = Completer();
    final deck = await marketDeck(market, isCurrent: (_) => isCurrent)
      ..watch('u1');
    final reading = deck.refresh();
    isCurrent = false;
    market.gate!.complete();
    await reading;
    expect(deck.offers, isEmpty);
    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
  });

  test('without an address it stays empty', () async {
    final deck = await marketDeck(null)
      ..watch('u1');
    await deck.refresh();
    expect((_ids(deck), deck.isLoaded), ('', false));
  });
}
