import 'package:flutter/material.dart';
import 'package:muto_feature/muto_feature.dart';

import '../../grid/home_widget.dart';
import 'market_card.dart';
import 'market_slot.dart';

const _moveTime = Duration(milliseconds: 420);
const _fadeTime = Duration(milliseconds: 220);

// null for a listing without a photo, only the large size asks
typedef MarketPhotoOf = Widget? Function(MutoOffer offer);
typedef MarketAnswer = void Function(MutoOffer offer, {required bool saves});

// the cards of one tile, the next ones move up as soon as one is let go
class MarketCards extends StatefulWidget {
  const MarketCards({
    super.key,
    required this.size,
    required this.offers,
    this.photoOf,
    this.onOpen,
    this.onAnswer,
  });

  final HomeWidgetSize size;
  final List<MutoOffer> offers;
  final MarketPhotoOf? photoOf;
  final ValueChanged<MutoOffer>? onOpen;
  final MarketAnswer? onAnswer;

  @override
  State<MarketCards> createState() => _MarketCardsState();
}

class _MarketCardsState extends State<MarketCards> {
  // the cards on their way out, each from the place it had
  final _leaving = <String, MarketSlot>{};

  @override
  void didUpdateWidget(MarketCards oldWidget) {
    super.didUpdateWidget(oldWidget);
    final ids = {for (final offer in widget.offers) offer.id};
    _leaving.removeWhere((id, _) => !ids.contains(id));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final staying = [
        for (final offer in widget.offers)
          if (!_leaving.containsKey(offer.id)) offer,
      ];
      final shown = staying.take(marketCardsShown(widget.size)).toList();
      return Stack(
        clipBehavior: Clip.none,
        children: [
          for (final (rank, offer) in shown.indexed.toList().reversed)
            _place(
              offer,
              marketSlot(
                widget.size,
                area: box.biggest,
                rank: rank,
                count: staying.length,
                id: offer.id,
              ),
              isFirst: rank == 0,
            ),
          for (final offer in widget.offers)
            if (_leaving[offer.id] case final slot?)
              _place(offer, slot, isFirst: false, isLeaving: true),
        ],
      );
    },
  );

  Widget _place(
    MutoOffer offer,
    MarketSlot slot, {
    required bool isFirst,
    bool isLeaving = false,
  }) {
    final isStill = MediaQuery.disableAnimationsOf(context);
    final duration = isStill ? Duration.zero : _moveTime;
    final onAnswer = widget.onAnswer;
    final isWide = widget.size == HomeWidgetSize.large;
    return AnimatedPositioned.fromRect(
      key: ValueKey(offer.id),
      rect: slot.rect,
      duration: duration,
      curve: Curves.easeOutBack,
      child: AnimatedRotation(
        turns: slot.degrees / 360,
        duration: duration,
        curve: Curves.easeOutBack,
        child: AnimatedOpacity(
          opacity: slot.isShown && !isLeaving ? 1 : 0,
          duration: isStill ? Duration.zero : _fadeTime,
          child: IgnorePointer(
            ignoring: !slot.isOpen || isLeaving,
            child: MarketCard(
              offer: offer,
              isWide: isWide,
              photo: isWide ? widget.photoOf?.call(offer) : null,
              isFirst: isFirst,
              isOpen: slot.isOpen,
              depth: slot.depth,
              onOpen: widget.onOpen == null
                  ? null
                  : () => widget.onOpen!(offer),
              onLeaving: () => setState(() => _leaving[offer.id] = slot),
              onGone: onAnswer == null
                  ? null
                  : (saves) => onAnswer(offer, saves: saves),
            ),
          ),
        ),
      ),
    );
  }
}
