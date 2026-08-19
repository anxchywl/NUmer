import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';

const _dot = 14.0;
const _halo = 34.0;
const _figureHeight = 24.0;

// from the top of the widget to the middle of its dot
const semesterDotAbove = _figureHeight + _halo / 2;

// the dot on the chosen semester with its gpa above, larger while it is held
class SemesterDot extends StatelessWidget {
  const SemesterDot({
    super.key,
    required this.gpa,
    required this.isHeld,
    required this.drawn,
  });

  final double? gpa;
  final bool isHeld;
  final Animation<double> drawn;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final locale = AppLocalizations.of(context)!.localeName;
    final gpa = this.gpa;
    final grow = NumerMotion.of(context, NumerMotion.slow);
    return ExcludeSemantics(
      child: FadeTransition(
        opacity: drawn,
        child: Column(
          children: [
            SizedBox(
              height: _figureHeight,
              child: AnimatedSlide(
                duration: grow,
                curve: NumerMotion.enter,
                offset: Offset(0, isHeld ? -0.2 : 0),
                child: OverflowBox(
                  maxHeight: double.infinity,
                  child: gpa == null
                      ? null
                      : Text(
                          formatGpa(locale, gpa),
                          softWrap: false,
                          style: context.text.itemStrong.copyWith(
                            color: colors.primary,
                          ),
                        ),
                ),
              ),
            ),
            AnimatedScale(
              duration: grow,
              curve: NumerMotion.enter,
              scale: isHeld ? 1.25 : 1,
              child: Container(
                width: _halo,
                height: _halo,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.primary.withValues(alpha: 0.12),
                ),
                child: Container(
                  width: _dot,
                  height: _dot,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
