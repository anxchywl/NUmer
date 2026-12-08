import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/widgets.dart' show ChangeNotifier, ImageProvider;
import 'package:muto_feature/muto_feature.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'market_source.dart';

const _fresh = Duration(minutes: 2);
const _enough = 8;
const _low = 4;
const _pagesAtOnce = 3;
const _kept = 20;
const _hiddenKept = 500;
const _since = '@';
const _hiddenFor = Duration(days: 30);

String marketDeckKey(String uid) => 'muto_v1_${uid}_deck';

// what is not interesting outlives a sign-out, only this device knows it
String marketHiddenKey(String uid) => 'market_hidden_v1_$uid';

// the newest offers for the widget on home, read only while such a widget is there
class MarketDeck extends ChangeNotifier {
  MarketDeck(
    this._prefs, {
    required this.connect,
    required this.isCurrent,
    this.now = DateTime.now,
  });

  final SharedPreferences _prefs;

  // null while the marketplace cannot be reached for this account
  final MarketSource? Function(String uid) connect;
  final bool Function(String uid) isCurrent;
  final DateTime Function() now;

  String _uid = '';
  MarketSource? _source;
  int _watchers = 0;
  List<MutoOffer> _offers = const [];
  // when each one was hidden, the oldest first
  Map<String, DateTime> _hidden = const {};
  // saved here while the server may still not list them
  final _taken = <String>{};
  int _saved = 0;
  String? _next;
  DateTime? _readAt;
  Future<void>? _reading;
  bool _isLoaded = false;
  bool _hasFailed = false;
  bool _isDisposed = false;

  List<MutoOffer> get offers => _offers;
  int get saved => _saved;
  int get hidden => _hidden.length;
  bool get isLoaded => _isLoaded;
  bool get hasFailed => _hasFailed;

  ImageProvider? photoOf(MutoOffer offer) {
    if (offer.photo == null || !isCurrent(_uid)) return null;
    return (_source ??= connect(_uid))?.photoOf(offer);
  }

  // tells nobody about the account, a widget calls it from inside a build
  void watch(String uid) {
    _watchers++;
    if (uid != _uid) _open(uid);
  }

  void unwatch() => _watchers--;

  void _open(String uid) {
    _source?.close();
    _source = null;
    _uid = uid;
    _next = _readAt = _reading = null;
    _taken.clear();
    _hasFailed = false;
    _hidden = _readHidden(uid);
    final (offers, saved) = _stored(uid);
    _offers = offers;
    _saved = saved;
    _isLoaded = _prefs.containsKey(marketDeckKey(uid));
  }

  Future<void> refresh({bool force = false}) {
    if (_watchers == 0 || _uid.isEmpty) return Future.value();
    final readAt = _readAt;
    final isFresh = readAt != null && now().difference(readAt) < _fresh;
    if (isFresh && !force) return Future.value();
    return _read(fromStart: true);
  }

  Future<void> _read({required bool fromStart}) {
    if (_reading case final reading?) return reading;
    late final Future<void> read;
    // another account may have begun its own by the time this one ends
    read = _load(fromStart: fromStart).whenComplete(() {
      if (identical(_reading, read)) _reading = null;
    });
    return _reading = read;
  }

  Future<void> _load({required bool fromStart}) async {
    final uid = _uid;
    final source = _source ??= connect(uid);
    if (source == null) return;
    try {
      final savedIds = await source.savedIds();
      final read = <String, MutoOffer>{
        if (!fromStart)
          for (final offer in _offers) offer.id: offer,
      };
      var next = fromStart ? null : _next;
      for (var page = 0; page < _pagesAtOnce; page++) {
        final result = await source.offers(after: next);
        next = result.next;
        for (final offer in result.offers) {
          if (!savedIds.contains(offer.id)) read[offer.id] = offer;
        }
        if (next == null || _unseen(read.values).length >= _enough) break;
      }
      if (_isGone(uid, source)) return;
      _forgetHidden();
      _next = next;
      _offers = _unseen(read.values);
      _taken.removeAll(savedIds);
      _saved = savedIds.length + _taken.length;
      _readAt = now();
      _isLoaded = true;
      _hasFailed = false;
      unawaited(_store());
    } on MutoFailure {
      if (_isGone(uid, source)) return;
      _hasFailed = true;
    }
    notifyListeners();
  }

  bool _isGone(String uid, MarketSource source) =>
      _isDisposed ||
      uid != _uid ||
      !identical(source, _source) ||
      !isCurrent(uid);

  List<MutoOffer> _unseen(Iterable<MutoOffer> offers) => [
    for (final offer in offers)
      if (!_isHidden(offer.id) && !_taken.contains(offer.id)) offer,
  ];

  void hide(MutoOffer offer) {
    if (!_remove(offer)) return;
    final next = {..._hidden, offer.id: now()};
    _hidden = Map.fromEntries(
      next.entries.skip(max(0, next.length - _hiddenKept)),
    );
    _storeHidden();
    _changed();
  }

  bool _isHidden(String id) {
    final since = _hidden[id];
    return since != null && now().difference(since) < _hiddenFor;
  }

  void _forgetHidden() {
    final before = _hidden.length;
    _hidden = {
      for (final MapEntry(:key, :value) in _hidden.entries)
        if (_isHidden(key)) key: value,
    };
    if (_hidden.length != before) _storeHidden();
  }

  void _storeHidden() => unawaited(
    _prefs.setStringList(marketHiddenKey(_uid), [
      for (final MapEntry(:key, :value) in _hidden.entries)
        '$key$_since${value.millisecondsSinceEpoch}',
    ]),
  );

  Map<String, DateTime> _readHidden(String uid) {
    final stored = _prefs.getStringList(marketHiddenKey(uid)) ?? const [];
    var isOld = false;
    final hidden = <String, DateTime>{};
    for (final entry in stored) {
      final [id, ...rest] = entry.split(_since);
      final ms = int.tryParse(rest.firstOrNull ?? '');
      // older versions kept the id alone, such a listing counts from now
      if (ms == null) isOld = true;
      hidden[id] = ms == null ? now() : DateTime.fromMillisecondsSinceEpoch(ms);
    }
    if (isOld) {
      _hidden = hidden;
      _storeHidden();
    }
    return hidden;
  }

  // a card that could not be saved comes back on top
  Future<void> save(MutoOffer offer) async {
    final uid = _uid;
    final source = _source ??= connect(uid);
    if (source == null || !_remove(offer)) return;
    _taken.add(offer.id);
    _saved++;
    _changed();
    try {
      await source.save(offer.id);
    } on MutoFailure {
      if (_isGone(uid, source) || !_taken.remove(offer.id)) return;
      _saved--;
      _offers = [offer, ..._offers];
      _hasFailed = true;
      _changed();
    }
  }

  bool _remove(MutoOffer offer) {
    final left = _offers.where((other) => other.id != offer.id).toList();
    if (left.length == _offers.length) return false;
    _offers = left;
    return true;
  }

  void _changed() {
    unawaited(_store());
    notifyListeners();
    if (_offers.length < _low && _next != null) {
      unawaited(_read(fromStart: false));
    }
  }

  Future<void> _store() => _prefs.setString(
    marketDeckKey(_uid),
    jsonEncode({
      'saved': _saved,
      'offers': [for (final offer in _offers.take(_kept)) offer.toJson()],
    }),
  );

  (List<MutoOffer>, int) _stored(String uid) {
    final text = _prefs.getString(marketDeckKey(uid));
    if (text == null) return (const [], 0);
    try {
      final stored = jsonDecode(text) as Map<String, Object?>;
      return (
        _unseen([
          for (final offer in stored['offers']! as List)
            ?MutoOffer.fromJson(offer as Map<String, Object?>),
        ]),
        stored['saved']! as int,
      );
    } on FormatException {
      return (const [], 0);
    } on TypeError {
      return (const [], 0);
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _source?.close();
    super.dispose();
  }
}
