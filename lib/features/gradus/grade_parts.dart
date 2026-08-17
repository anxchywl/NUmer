import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

const double gradesTarget = 48;
const double _lineHeight = 52;

// a long value wraps so the title keeps room
const double _valueShare = 0.55;

TextStyle gradesQuiet(BuildContext context) =>
    context.text.label.copyWith(fontWeight: FontWeight.w400);

// a name on the left and a figure on the right, both wrap rather than shorten
class GradesLine extends StatelessWidget {
  const GradesLine({
    super.key,
    required this.title,
    required this.value,
    this.titleStyle,
    this.onTap,
  });

  final String title;
  final String value;
  final TextStyle? titleStyle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final line = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _lineHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: NumerSpace.sm),
        child: Row(
          spacing: NumerSpace.md,
          children: [
            Expanded(
              child: Text(title, style: titleStyle ?? context.text.item),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * _valueShare,
              ),
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: context.text.itemStrong.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return onTap == null
        ? MergeSemantics(child: line)
        : NumerPressable(onTap: onTap, child: line);
  }
}

class GradesSoftButton extends StatelessWidget {
  const GradesSoftButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => NumerPressable(
    onTap: onTap,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(NumerRadius.full),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: gradesTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: NumerSpace.lg,
            vertical: NumerSpace.sm,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              label,
              style: context.text.itemStrong.copyWith(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class GradesHint extends StatelessWidget {
  const GradesHint(this.text, {super.key, this.isError = false});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: gradesQuiet(
        context,
      ).copyWith(color: isError ? Theme.of(context).colorScheme.error : null),
    ),
  );
}
