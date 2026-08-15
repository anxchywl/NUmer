import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'semester_line.dart';

const _unfold = Duration(milliseconds: 460);
const _fold = Duration(milliseconds: 300);

// long enough to see where the choice went
const _rest = Duration(milliseconds: 460);

const _corners = BorderRadius.vertical(
  bottom: Radius.circular(NumerRadius.tile),
);

// the title of the tab while there are semesters to go between
class SemesterTitle extends StatelessWidget {
  const SemesterTitle({
    super.key,
    required this.semester,
    required this.isOpen,
    required this.onTap,
  });

  final SemesterResult semester;
  final bool isOpen;

  // null while there is no other semester
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final name = Text(
      semesterTitle(AppLocalizations.of(context)!, semester),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    if (onTap == null) return name;
    return NumerPressable(
      onTap: onTap,
      child: SizedBox(
        height: 48,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [
            Flexible(child: name),
            AnimatedRotation(
              turns: isOpen ? 0.5 : 0,
              duration: NumerMotion.of(context, _fold),
              curve: NumerMotion.enter,
              child: Icon(
                Icons.keyboard_arrow_down,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// unfolds from the header and dims the page below, each pick shows at once
Future<void> showSemesterChooser(
  BuildContext context, {
  required double top,
  required List<SemesterResult> semesters,
  required String chosen,
  required ValueChanged<String> onPick,
}) => Navigator.of(context, rootNavigator: true).push(
  _ChooserRoute(
    top: top,
    semesters: semesters,
    chosen: chosen,
    onPick: onPick,
    label: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    isStill: MediaQuery.disableAnimationsOf(context),
  ),
);

class _ChooserRoute extends PopupRoute<void> {
  _ChooserRoute({
    required this.top,
    required this.semesters,
    required this.chosen,
    required this.onPick,
    required this.label,
    required this.isStill,
  });

  final double top;
  final List<SemesterResult> semesters;
  final String chosen;
  final ValueChanged<String> onPick;
  final String label;
  final bool isStill;

  @override
  Color? get barrierColor => null;

  // covers the header too, so a tap on the title folds it again
  @override
  bool get barrierDismissible => true;

  @override
  String get barrierLabel => label;

  @override
  Duration get transitionDuration => isStill ? Duration.zero : _unfold;

  @override
  Duration get reverseTransitionDuration => isStill ? Duration.zero : _fold;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => _Chooser(route: this, animation: animation);
}

class _Chooser extends StatefulWidget {
  const _Chooser({required this.route, required this.animation});

  final _ChooserRoute route;
  final Animation<double> animation;

  @override
  State<_Chooser> createState() => _ChooserState();
}

class _ChooserState extends State<_Chooser> {
  late final CurvedAnimation _shown;
  late String _chosen = widget.route.chosen;
  Timer? _closing;

  @override
  void initState() {
    super.initState();
    _shown = CurvedAnimation(
      parent: widget.animation,
      curve: NumerMotion.enter,
      reverseCurve: NumerMotion.exit,
    );
  }

  @override
  void dispose() {
    _closing?.cancel();
    _shown.dispose();
    super.dispose();
  }

  void _pick(String id) {
    _closing?.cancel();
    if (id == _chosen) return;
    setState(() => _chosen = id);
    widget.route.onPick(id);
  }

  void _settle() {
    _closing?.cancel();
    _closing = Timer(_rest, () {
      if (mounted && widget.route.isCurrent) Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Stack(
      children: [
        Positioned.fill(
          top: widget.route.top,
          child: IgnorePointer(
            child: FadeTransition(
              opacity: _shown,
              child: ColoredBox(color: colors.scrim.withValues(alpha: 0.38)),
            ),
          ),
        ),
        Positioned(
          top: widget.route.top,
          left: 0,
          right: 0,
          child: ClipRRect(
            borderRadius: _corners,
            child: Material(
              color: colors.surface,
              child: SizeTransition(
                sizeFactor: _shown,
                axisAlignment: 1,
                child: FadeTransition(
                  opacity: _shown,
                  child: SemesterLine(
                    semesters: widget.route.semesters,
                    chosen: _chosen,
                    drawn: _shown,
                    onPick: _pick,
                    onSettled: _settle,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
