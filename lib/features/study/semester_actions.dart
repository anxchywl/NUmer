import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

const _smallest = 0.6;
const _quarter = 0.25;

typedef SemesterActionPlaces = ({Rect remove, Rect add});

// an action of the header, away while the ones of the chooser stand in its place
class HeaderActionSlot extends StatelessWidget {
  const HeaderActionSlot({
    super.key,
    required this.isAway,
    required this.child,
  });

  final bool isAway;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final duration = NumerMotion.of(context, NumerMotion.slow);
    return AnimatedScale(
      scale: isAway ? _smallest : 1,
      duration: duration,
      curve: NumerMotion.enter,
      child: AnimatedOpacity(
        opacity: isAway ? 0 : 1,
        duration: duration,
        child: child,
      ),
    );
  }
}

// lies over the header while the chooser is open, a null callback keeps its icon still
class SemesterActions extends StatelessWidget {
  const SemesterActions({
    super.key,
    required this.places,
    required this.shown,
    required this.isAway,
    required this.onAdd,
    required this.onRemove,
  });

  final SemesterActionPlaces places;
  final Animation<double> shown;
  final bool isAway;
  final VoidCallback onAdd;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return IgnorePointer(
      ignoring: isAway,
      child: ExcludeSemantics(
        excluding: isAway,
        child: Stack(
          children: [
            Positioned.fromRect(
              rect: places.remove,
              child: _arriving(
                NumerIconAction(
                  tooltip: l10n.semesterRemove,
                  onPressed: onRemove,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
            ),
            Positioned.fromRect(
              rect: places.add,
              child: _arriving(
                NumerIconAction(
                  tooltip: l10n.semesterAdd,
                  onPressed: onAdd,
                  // the header has the same plus, the turn says it changed
                  icon: RotationTransition(
                    turns: shown.drive(Tween(begin: -_quarter, end: 0)),
                    child: const Icon(Icons.add),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _arriving(Widget action) => HeaderActionSlot(
    isAway: isAway,
    child: FadeTransition(
      opacity: shown,
      child: ScaleTransition(
        scale: shown.drive(Tween(begin: _smallest, end: 1)),
        child: action,
      ),
    ),
  );
}
