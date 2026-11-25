import 'package:flutter/material.dart';
import 'package:muto_feature/muto_feature.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';

import '../../grid/home_widget.dart';
import '../face_text.dart';
import '../home_face_frame.dart';
import 'market_cards.dart';
import 'market_cards_skeleton.dart';

class MarketFaceData {
  const MarketFaceData({
    required this.offers,
    this.saved = 0,
    this.passed = 0,
    this.isLoaded = true,
    this.isOffline = false,
  });

  final List<MutoOffer> offers;
  final int saved;
  final int passed;
  final bool isLoaded;
  final bool isOffline;
}

class MarketFaceView extends StatelessWidget {
  const MarketFaceView({
    super.key,
    required this.size,
    required this.data,
    this.photoOf,
    this.onOpenAll,
    this.onOpen,
    this.onAnswer,
  });

  final HomeWidgetSize size;
  final MarketFaceData data;
  final MarketPhotoOf? photoOf;
  final VoidCallback? onOpenAll;
  final ValueChanged<MutoOffer>? onOpen;
  final MarketAnswer? onAnswer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasOffers = data.offers.isNotEmpty;
    final isWaiting = !hasOffers && !data.isLoaded && !data.isOffline;
    return HomeFaceFrame(
      size: size,
      onTap: onOpenAll,
      child: Padding(
        padding: const EdgeInsets.all(NumerSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: NumerSpace.sm,
          children: [
            if (hasOffers)
              FaceLine(l10n.homeMarketNew, context.text.label)
            else if (isWaiting)
              NumerSkeletonShape(
                child: NumerSkeletonLine(context.text.label, width: 40),
              ),
            Expanded(
              child: hasOffers
                  ? MarketCards(
                      size: size,
                      offers: data.offers,
                      photoOf: photoOf,
                      onOpen: onOpen,
                      onAnswer: onAnswer,
                    )
                  : isWaiting
                  ? MarketCardsSkeleton(size: size)
                  : _nothing(context, l10n),
            ),
            if (size != HomeWidgetSize.small) _counts(context, l10n),
          ],
        ),
      ),
    );
  }

  Widget _nothing(BuildContext context, AppLocalizations l10n) => Center(
    child: Text(
      data.isLoaded ? l10n.homeMarketCaughtUp : l10n.homeMarketOffline,
      maxLines: 3,
      textAlign: TextAlign.center,
      style: context.text.heading,
    ),
  );

  Widget _counts(BuildContext context, AppLocalizations l10n) => Row(
    children: [
      Expanded(
        child: FaceLine(l10n.homeMarketPassed(data.passed), context.text.label),
      ),
      Expanded(
        child: FaceLine(
          l10n.homeMarketSaved(data.saved),
          context.text.label,
          alignment: AlignmentDirectional.centerEnd,
        ),
      ),
    ],
  );
}
