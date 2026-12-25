import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import '../data/class_timetable.dart';
import 'class_texts.dart';
import 'dashed_border.dart';

const _dimmed = 0.4;

// how far a full class fades, and its words under what is said across it
const _veil = 0.55;
const _under = 0.35;

// below it there is no room for the kind, and then not for the name either
const _short = 64.0;
const _tight = 44.0;
const _underTight = 0.15;

@immutable
class WeekBlock {
  const WeekBlock({
    required this.key,
    required this.meet,
    required this.title,
    required this.label,
    required this.fill,
    required this.semantics,
    required this.onTap,
    this.ink,
    this.over,
    this.isDimmed = false,
    this.isPlace = false,
  });

  // the same class glides when its time changes
  final Object key;
  final ClassMeet meet;
  final String title;
  final String label;
  final Color fill;
  final Color? ink;

  // said across the block, which fades under it
  final String? over;
  final String semantics;
  final VoidCallback? onTap;
  final bool isDimmed;

  // a time the class could take, drawn with a dashed edge
  final bool isPlace;
}

class ClassBlock extends StatelessWidget {
  const ClassBlock(this.block, {super.key});

  final WeekBlock block;

  @override
  Widget build(BuildContext context) {
    final duration = NumerMotion.of(context, NumerMotion.slow);
    final scheme = Theme.of(context).colorScheme;
    final ink = block.ink ?? scheme.onSurface;
    final over = block.over;
    return AnimatedOpacity(
      duration: duration,
      opacity: block.isDimmed ? _dimmed : 1,
      child: NumerPressable(
        onTap: block.onTap,
        style: NumerPressStyle.tile,
        semanticLabel: block.semantics,
        child: AnimatedContainer(
          duration: duration,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: over == null
                ? block.fill
                : Color.lerp(block.fill, scheme.surface, _veil),
            borderRadius: BorderRadius.circular(NumerRadius.md),
          ),
          child: LayoutBuilder(
            builder: (context, box) {
              final isShort = over != null && box.maxHeight < _short;
              return Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedOpacity(
                    duration: duration,
                    opacity: over == null
                        ? 1
                        : box.maxHeight < _tight
                        ? _underTight
                        : _under,
                    child: _words(
                      context,
                      ink,
                      duration,
                      isShort ? '' : block.label,
                    ),
                  ),
                  if (over != null) _Over(over, ink),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // a short class shows as much as it has room for
  Widget _words(
    BuildContext context,
    Color ink,
    Duration duration,
    String label,
  ) => OverflowBox(
    alignment: Alignment.topLeft,
    minHeight: 0,
    maxHeight: double.infinity,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(6, 5, 2, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              block.title,
              style: context.text.labelStrong.copyWith(color: ink),
            ),
          ),
          AnimatedSwitcher(
            duration: duration,
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topLeft,
              children: [...previous, ?current],
            ),
            child: Text(
              label.replaceAll('/', '/\u200b'),
              key: ValueKey(label),
              maxLines: 2,
              overflow: TextOverflow.clip,
              style: context.text.micro.copyWith(color: ink),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Over extends StatelessWidget {
  const _Over(this.text, this.ink);

  final String text;
  final Color ink;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: NumerSpace.xs),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, style: context.text.labelStrong.copyWith(color: ink)),
    ),
  );
}

class FreePlace extends StatelessWidget {
  const FreePlace(this.block, {super.key});

  final WeekBlock block;

  @override
  Widget build(BuildContext context) => NumerPressable(
    onTap: block.onTap,
    style: NumerPressStyle.tile,
    semanticLabel: block.semantics,
    child: CustomPaint(
      foregroundPainter: DashedBorder(block.ink!, NumerRadius.md),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: block.fill,
          borderRadius: BorderRadius.circular(NumerRadius.md),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              if (block.over case final over?)
                Text(
                  over,
                  style: context.text.labelStrong.copyWith(color: block.ink),
                ),
              Text(
                clockText(block.meet.from),
                style: context.text.micro.copyWith(color: block.ink),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
