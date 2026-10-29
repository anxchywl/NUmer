import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

const _sharpestHeight = 96;

// the photo of a listing, only the card shows until it is there or when it is not
class MarketPhoto extends StatelessWidget {
  const MarketPhoto(this.photo, {super.key});

  final ImageProvider photo;

  @override
  Widget build(BuildContext context) => Image(
    image: ResizeImage(
      photo,
      height: (_sharpestHeight * MediaQuery.devicePixelRatioOf(context))
          .round(),
    ),
    fit: BoxFit.cover,
    excludeFromSemantics: true,
    gaplessPlayback: true,
    frameBuilder: (context, child, frame, isAtOnce) => isAtOnce
        ? child
        : AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: NumerMotion.of(context, NumerMotion.base),
            child: child,
          ),
    errorBuilder: (_, _, _) => const SizedBox.shrink(),
  );
}
