import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/pop_in.dart';

const _target = 48.0;
const groupButtonHeight = 52.0;
const _check = 24.0;

// the button of the groups pages, a spinner takes the place of its words
class GroupButton extends StatelessWidget {
  const GroupButton({
    super.key,
    required this.label,
    required this.onTap,
    this.semanticLabel,
    this.isLoading = false,
    this.isDone = false,
    this.isTonal = false,
    this.isDestructive = false,
  });

  final String label;

  // null draws it grey
  final VoidCallback? onTap;
  final String? semanticLabel;
  final bool isLoading;

  // a check stands where the spinner was
  final bool isDone;
  final bool isTonal;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isOff = onTap == null && !isLoading && !isDone;
    final ink = isOff
        ? scheme.onSurface.withValues(alpha: 0.38)
        : isDestructive
        ? scheme.error
        : isTonal
        ? scheme.onSurfaceVariant
        : scheme.onPrimaryContainer;
    final fill = isDestructive
        ? scheme.error.withValues(alpha: isOff ? 0.06 : 0.12)
        : scheme.primaryContainer.withValues(alpha: isOff ? 0.38 : 1);
    final style = isTonal ? context.text.itemStrong : context.text.action;
    return NumerPressable(
      touch: NumerTouch.button,
      onTap: isLoading || isDone ? null : onTap,
      semanticLabel: isLoading ? null : semanticLabel,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _target),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Container(
            constraints: const BoxConstraints(
              minWidth: 112,
              minHeight: groupButtonHeight,
            ),
            decoration: BoxDecoration(
              color: isTonal ? null : fill,
              borderRadius: BorderRadius.circular(NumerRadius.full),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: NumerSpace.lg,
              vertical: NumerSpace.sm,
            ),
            alignment: Alignment.center,
            child: IconTheme.merge(
              data: IconThemeData(color: ink),
              child: DefaultTextStyle(
                style: style.copyWith(color: ink),
                child: _Words(
                  label: label,
                  isLoading: isLoading,
                  isDone: isDone,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// a word in the accent colour, for the quieter of two ways on
class GroupTextButton extends StatelessWidget {
  const GroupTextButton({
    super.key,
    required this.label,
    required this.onTap,
    this.semanticLabel,
    this.isLoading = false,
    this.isDone = false,
  });

  final String label;
  final VoidCallback onTap;
  final String? semanticLabel;
  final bool isLoading;

  // a check stands where the spinner was
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return NumerPressable(
      onTap: isLoading || isDone ? null : onTap,
      semanticLabel: isLoading ? null : semanticLabel,
      child: Container(
        constraints: const BoxConstraints(
          minWidth: _target,
          minHeight: _target,
        ),
        padding: const EdgeInsets.symmetric(horizontal: NumerSpace.xs),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: IconTheme.merge(
            data: IconThemeData(color: color),
            child: DefaultTextStyle(
              style: context.text.itemStrong.copyWith(color: color),
              child: _Words(label: label, isLoading: isLoading, isDone: isDone),
            ),
          ),
        ),
      ),
    );
  }
}

class _Words extends StatelessWidget {
  const _Words({
    required this.label,
    required this.isLoading,
    required this.isDone,
  });

  final String label;
  final bool isLoading;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final words = NumerButtonChild(
      label: label,
      loading: isLoading,
      loadingHint: l10n.loadingHint,
    );
    if (!isDone) return words;
    return Stack(
      alignment: Alignment.center,
      children: [
        // the button keeps its size
        Visibility.maintain(visible: false, child: words),
        PopIn(
          child: Icon(
            Icons.check_rounded,
            size: _check,
            semanticLabel: l10n.joinedSuccessfully,
          ),
        ),
      ],
    );
  }
}
