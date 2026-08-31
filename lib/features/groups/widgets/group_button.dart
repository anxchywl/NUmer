import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

const _target = 48.0;

// the button of the groups pages, a spinner takes the place of its words
class GroupButton extends StatelessWidget {
  const GroupButton({
    super.key,
    required this.label,
    required this.onTap,
    this.semanticLabel,
    this.isLoading = false,
    this.isTonal = false,
    this.isDestructive = false,
  }) : _isSmall = false;

  const GroupButton.small({
    super.key,
    required this.label,
    required this.onTap,
    this.semanticLabel,
    this.isLoading = false,
    this.isTonal = false,
  }) : _isSmall = true,
       isDestructive = false;

  final String label;

  // null draws it grey
  final VoidCallback? onTap;
  final String? semanticLabel;
  final bool isLoading;
  final bool isTonal;
  final bool isDestructive;
  final bool _isSmall;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isOff = onTap == null && !isLoading;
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
    final style = _isSmall || isTonal
        ? context.text.itemStrong
        : context.text.action;
    return NumerPressable(
      onTap: isLoading ? null : onTap,
      semanticLabel: isLoading ? null : semanticLabel,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _target),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Container(
            constraints: BoxConstraints(
              minWidth: _isSmall ? 64 : 112,
              minHeight: _isSmall ? 44 : 52,
            ),
            decoration: BoxDecoration(
              color: isTonal ? null : fill,
              borderRadius: BorderRadius.circular(NumerRadius.full),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: NumerSpace.lg,
              vertical: NumerSpace.sm,
            ),
            alignment: _isSmall ? null : Alignment.center,
            child: IconTheme.merge(
              data: IconThemeData(color: ink),
              child: DefaultTextStyle(
                style: style.copyWith(color: ink),
                child: NumerButtonChild(
                  label: label,
                  loading: isLoading,
                  loadingHint: AppLocalizations.of(context)!.loadingHint,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
