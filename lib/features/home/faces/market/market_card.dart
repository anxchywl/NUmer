import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:muto_feature/muto_feature.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';

import '../face_text.dart';
import 'market_texts.dart';

const _farEnough = 0.35;
const _flick = 500.0;
const _flickFrom = 20.0;
const _leaveTime = Duration(milliseconds: 220);

// a price tag that is swiped right to save it and left to be rid of it
class MarketCard extends StatefulWidget {
  const MarketCard({
    super.key,
    required this.offer,
    required this.isWide,
    required this.isFirst,
    required this.isOpen,
    required this.depth,
    this.photo,
    this.onOpen,
    this.onLeaving,
    this.onGone,
  });

  final MutoOffer offer;
  final bool isWide;
  final bool isFirst;
  final bool isOpen;
  final int depth;
  final Widget? photo;
  final VoidCallback? onOpen;
  final VoidCallback? onLeaving;

  // true when it was saved
  final ValueChanged<bool>? onGone;

  @override
  State<MarketCard> createState() => _MarketCardState();
}

class _MarketCardState extends State<MarketCard>
    with SingleTickerProviderStateMixin {
  late final _x = AnimationController.unbounded(vsync: this, value: 0);
  double _width = 1;
  bool _isFar = false;
  bool _isLeaving = false;

  @override
  void dispose() {
    _x.dispose();
    super.dispose();
  }

  void _drag(DragUpdateDetails details) {
    if (_isLeaving) return;
    _x.value += details.delta.dx;
    final isFar = _x.value.abs() >= _farEnough * _width;
    if (isFar != _isFar) NumerFeedback.play(NumerTouch.pick);
    _isFar = isFar;
  }

  void _release(DragEndDetails details) {
    if (_isLeaving) return;
    final x = _x.value;
    final velocity = details.velocity.pixelsPerSecond.dx;
    final isFlicked =
        velocity.abs() > _flick &&
        x.abs() > _flickFrom &&
        velocity.sign == x.sign;
    if (_isFar || isFlicked) {
      _leave(saves: x > 0);
    } else {
      _x.springTo(0, NumerSpring.release, velocity: velocity);
    }
  }

  void _cancel() {
    if (!_isLeaving) _x.springTo(0, NumerSpring.release);
  }

  void _leave({required bool saves}) {
    if (_isLeaving || widget.onGone == null) return;
    _isLeaving = true;
    NumerFeedback.play(saves ? NumerTouch.done : NumerTouch.remove);
    widget.onLeaving?.call();
    if (MediaQuery.disableAnimationsOf(context)) return widget.onGone!(saves);
    _x
        .animateTo(
          (saves ? 1.3 : -1.3) * _width,
          duration: _leaveTime,
          curve: Curves.easeOut,
        )
        .whenComplete(() => widget.onGone!(saves));
  }

  @override
  Widget build(BuildContext context) {
    final canSwipe = widget.isOpen && widget.onGone != null;
    return LayoutBuilder(
      builder: (context, box) {
        _width = box.maxWidth;
        return GestureDetector(
          onHorizontalDragUpdate: canSwipe ? _drag : null,
          onHorizontalDragEnd: canSwipe ? _release : null,
          onHorizontalDragCancel: canSwipe ? _cancel : null,
          excludeFromSemantics: true,
          child: AnimatedBuilder(
            animation: _x,
            builder: (context, face) => Stack(
              fit: StackFit.expand,
              children: [
                if (_x.value != 0) _Answer(x: _x.value, width: _width),
                Transform.translate(
                  offset: Offset(_x.value, 0),
                  child: Transform.rotate(
                    angle: MediaQuery.disableAnimationsOf(context)
                        ? 0
                        : (_x.value / _width * 0.2).clamp(-0.1, 0.1),
                    child: face,
                  ),
                ),
              ],
            ),
            child: _face(context),
          ),
        );
      },
    );
  }

  Widget _face(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tag = _Tag(
      offer: widget.offer,
      isWide: widget.isWide,
      isFirst: widget.isFirst,
      isOpen: widget.isOpen,
      depth: widget.depth,
      photo: widget.photo,
    );
    if (!widget.isOpen) return ExcludeSemantics(child: tag);
    return MergeSemantics(
      child: Semantics(
        customSemanticsActions: widget.onGone == null
            ? null
            : {
                CustomSemanticsAction(label: l10n.homeMarketSave): () =>
                    _leave(saves: true),
                CustomSemanticsAction(label: l10n.homeMarketPass): () =>
                    _leave(saves: false),
              },
        child: NumerPressable(
          onTap: widget.onOpen,
          style: NumerPressStyle.tile,
          semanticLabel: '${widget.offer.title}, ${l10n.price(widget.offer)}',
          child: tag,
        ),
      ),
    );
  }
}

// what letting go would do, uncovered by the card
class _Answer extends StatelessWidget {
  const _Answer({required this.x, required this.width});

  final double x;
  final double width;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final saves = x > 0;
    return ExcludeSemantics(
      child: FadeTransition(
        opacity: AlwaysStoppedAnimation((x.abs() / (width * 0.2)).clamp(0, 1)),
        child: Container(
          alignment: saves ? Alignment.centerLeft : Alignment.centerRight,
          padding: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
          decoration: BoxDecoration(
            color: saves
                ? scheme.primaryContainer
                : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(NumerRadius.lg),
          ),
          child: FaceLine(
            saves ? l10n.homeMarketSave : l10n.homeMarketPass,
            context.text.labelStrong.copyWith(
              color: saves
                  ? scheme.onPrimaryContainer
                  : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({
    required this.offer,
    required this.isWide,
    required this.isFirst,
    required this.isOpen,
    required this.depth,
    required this.photo,
  });

  final MutoOffer offer;
  final bool isWide;
  final bool isFirst;
  final bool isOpen;
  final int depth;
  final Widget? photo;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isLight = scheme.brightness == Brightness.light;
    final hole = isWide ? 14.0 : 12.0;
    return AnimatedContainer(
      duration: NumerMotion.of(context, NumerMotion.slow),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: switch (depth) {
          0 => scheme.surfaceContainerHigh,
          1 => scheme.surfaceContainerHighest,
          _ => Color.lerp(
            scheme.surfaceContainerHighest,
            scheme.surfaceContainerHigh,
            0.5,
          ),
        },
        borderRadius: BorderRadius.circular(NumerRadius.lg),
        boxShadow: isLight ? NumerShadow.card(scheme.shadow) : null,
      ),
      child: AnimatedOpacity(
        opacity: isOpen ? 1 : 0,
        duration: NumerMotion.of(context, NumerMotion.base),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // the hole of a price tag, the tile shows through it
            Align(
              alignment: isWide ? Alignment.centerLeft : Alignment.topLeft,
              child: Transform.translate(
                offset: isWide ? Offset(-hole / 2, 0) : Offset(14, -hole / 2),
                child: Container(
                  width: hole,
                  height: hole,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            isWide ? _wide(context) : _tall(context),
          ],
        ),
      ),
    );
  }

  Widget _wide(BuildContext context) => Row(
    children: [
      Expanded(
        child: Padding(
          padding: const EdgeInsets.only(
            left: NumerSpace.xl,
            right: NumerSpace.md,
          ),
          child: FaceBlock(
            alignment: AlignmentDirectional.centerStart,
            child: _words(context),
          ),
        ),
      ),
      if (photo case final photo?) AspectRatio(aspectRatio: 1, child: photo),
    ],
  );

  Widget _tall(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      NumerSpace.md,
      NumerSpace.xs,
      NumerSpace.md,
      10,
    ),
    child: FaceBlock(child: _words(context)),
  );

  Widget _words(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [_price(context), FaceName(offer.title, context.text.item)],
  );

  Widget _price(BuildContext context) {
    final (figure, unit) = AppLocalizations.of(context)!.priceParts(offer);
    final text = context.text;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text.rich(
        TextSpan(
          style: text.figure.copyWith(
            color: isFirst ? Theme.of(context).colorScheme.primary : null,
          ),
          children: [
            TextSpan(text: figure),
            if (unit.isNotEmpty)
              TextSpan(
                text: ' $unit',
                style: text.heading.copyWith(color: text.label.color),
              ),
          ],
        ),
        maxLines: 1,
        softWrap: false,
      ),
    );
  }
}
