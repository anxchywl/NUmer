import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/spring_value.dart';

const habitBadgeTarget = 48.0;
const _circle = 24.0;

// the round minus on the corner of a row while habits are edited
class HabitRemoveBadge extends StatelessWidget {
  const HabitRemoveBadge({
    super.key,
    required this.name,
    required this.isShown,
    required this.onTap,
  });

  final String name;
  final bool isShown;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SpringValue(
    value: isShown ? 1 : 0,
    spring: NumerSpring.pop,
    builder: (context, shown) {
      if (!isShown && shown <= 0.01) return const SizedBox.shrink();
      return IgnorePointer(
        ignoring: !isShown,
        child: FadeTransition(
          opacity: AlwaysStoppedAnimation(shown.clamp(0.0, 1.0)),
          child: Transform.scale(
            scale: shown,
            child: Tooltip(
              message: AppLocalizations.of(context)!.habitDeleteNamed(name),
              excludeFromSemantics: true,
              child: NumerPressable(
                semanticLabel: AppLocalizations.of(
                  context,
                )!.habitDeleteNamed(name),
                onTap: onTap,
                child: const SizedBox.square(
                  dimension: habitBadgeTarget,
                  child: Center(child: _Minus()),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _Minus extends StatelessWidget {
  const _Minus();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: _circle,
      height: _circle,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        shape: BoxShape.circle,
      ),
      child: Container(
        width: 10,
        height: 2,
        decoration: BoxDecoration(
          color: scheme.onSurface,
          borderRadius: BorderRadius.circular(NumerRadius.full),
        ),
      ),
    );
  }
}
