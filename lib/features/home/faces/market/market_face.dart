import 'dart:async';

import 'package:flutter/material.dart';
import 'package:muto_feature/muto_feature.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/muto/muto.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../../grid/home_widget.dart';
import 'market_face_view.dart';
import 'market_photo.dart';

class MarketFace extends StatefulWidget {
  const MarketFace({super.key, required this.size, required this.onOpen});

  final HomeWidgetSize size;
  final void Function(BuildContext, String? listingId)? onOpen;

  @override
  State<MarketFace> createState() => _MarketFaceState();
}

class _MarketFaceState extends State<MarketFace> {
  late final AppLifecycleListener _app;
  MarketDeck? _deck;
  String? _uid;

  @override
  void initState() {
    super.initState();
    _app = AppLifecycleListener(onShow: _refresh);
  }

  // runs again when home comes back from another tab or a page above it
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uid = context.watch<AuthController>().currentUser?.uid ?? '';
    final deck = context.read<MarketDeck>();
    if (uid != _uid || deck != _deck) {
      _deck?.unwatch();
      _uid = uid;
      _deck = deck..watch(uid);
    }
    final isInFront =
        TickerMode.of(context) && ModalRoute.isCurrentOf(context) != false;
    // the answer notifies, which a build may not
    if (isInFront) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
    }
  }

  void _refresh() {
    if (mounted) unawaited(_deck!.refresh());
  }

  @override
  void dispose() {
    _app.dispose();
    _deck?.unwatch();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deck = _deck!;
    final open = widget.onOpen;
    return ListenableBuilder(
      listenable: deck,
      builder: (context, _) => MarketFaceView(
        size: widget.size,
        data: MarketFaceData(
          offers: deck.offers,
          saved: deck.saved,
          passed: deck.hidden,
          isLoaded: deck.isLoaded,
          isOffline: deck.hasFailed,
        ),
        photoOf: (offer) {
          final photo = deck.photoOf(offer);
          return photo == null ? null : MarketPhoto(photo);
        },
        onOpenAll: open == null ? null : () => open(context, null),
        onOpen: open == null ? null : (offer) => open(context, offer.id),
        onAnswer: (offer, {required saves}) =>
            saves ? unawaited(deck.save(offer)) : deck.hide(offer),
      ),
    );
  }
}

class MarketFaceExample extends StatelessWidget {
  const MarketFaceExample({super.key, required this.size});

  final HomeWidgetSize size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tones = [
      scheme.primaryContainer,
      scheme.tertiaryContainer,
      scheme.secondaryContainer,
    ];
    final offers = marketExample(AppLocalizations.of(context)!);
    return MarketFaceView(
      size: size,
      data: MarketFaceData(offers: offers, saved: 2, passed: 3),
      photoOf: (offer) =>
          ColoredBox(color: tones[offers.indexOf(offer) % tones.length]),
    );
  }
}

const _examplePrices = [2500, 6000, 3000, 12000];

List<MutoOffer> marketExample(AppLocalizations l10n) => [
  for (final (i, title) in l10n.homeExampleOffers.split(',').indexed)
    MutoOffer(
      id: 'example$i',
      title: title,
      kind: ListingKind.sale,
      amount: _examplePrices[i],
      currency: Currency.kzt,
    ),
];
