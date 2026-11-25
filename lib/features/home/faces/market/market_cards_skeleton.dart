import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import '../../grid/home_widget.dart';
import 'market_slot.dart';

// the usual pile, only the cards on top are drawn
const _cards = 4;

// the cards that lie on top once the marketplace has answered
class MarketCardsSkeleton extends StatelessWidget {
  const MarketCardsSkeleton({super.key, required this.size});

  final HomeWidgetSize size;

  @override
  Widget build(BuildContext context) => NumerSkeletonShape(
    child: LayoutBuilder(
      builder: (context, box) => Stack(
        children: [
          for (var rank = 0; rank < _cards; rank++)
            if (_slot(box.biggest, rank) case final slot when slot.isOpen)
              Positioned.fromRect(
                rect: slot.rect,
                child: const NumerSkeletonBox(radius: NumerRadius.lg),
              ),
        ],
      ),
    ),
  );

  MarketSlot _slot(Size area, int rank) =>
      marketSlot(size, area: area, rank: rank, count: _cards, id: '');
}
