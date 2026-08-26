import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/sheet_morph.dart';
import 'package:numer_app/shared/widgets/title_button.dart';

import 'semester_actions.dart';
import 'semester_line.dart';
import 'term_form.dart';

const _unfold = Duration(milliseconds: 460);
const _fold = Duration(milliseconds: 300);

// long enough to see where the choice went
const _rest = Duration(milliseconds: 460);

const _corners = BorderRadius.vertical(
  bottom: Radius.circular(NumerRadius.tile),
);

// the semester names the tab and opens the way to the others, null before there is one
class SemesterTitle extends StatelessWidget {
  const SemesterTitle({
    super.key,
    required this.semester,
    required this.isOpen,
    required this.onTap,
  });

  final SemesterResult? semester;
  final bool isOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return TitleButton(
      label: switch (semester) {
        null => l10n.navStudy,
        final semester => semesterTitle(l10n, semester),
      },
      isOpen: isOpen,
      onTap: onTap,
    );
  }
}

// unfolds from the header and dims the page below, each pick shows at once
Future<void> showSemesterChooser(
  BuildContext context, {
  required double top,
  required SemesterActionPlaces actions,
  required List<SemesterResult> semesters,
  required String? chosen,
  required ValueChanged<String> onPick,
  required ValueChanged<Term> onAdd,
  required ValueChanged<String> onRemove,
  required VoidCallback onGone,
}) {
  final route = _ChooserRoute(
    top: top,
    actions: actions,
    semesters: semesters,
    chosen: chosen,
    onPick: onPick,
    onAdd: onAdd,
    onRemove: onRemove,
    label: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    isStill: MediaQuery.disableAnimationsOf(context),
  );
  route.completed.then((_) => onGone()).ignore();
  return Navigator.of(context, rootNavigator: true).push(route);
}

class _ChooserRoute extends PopupRoute<void> {
  _ChooserRoute({
    required this.top,
    required this.actions,
    required this.semesters,
    required this.chosen,
    required this.onPick,
    required this.onAdd,
    required this.onRemove,
    required this.label,
    required this.isStill,
  });

  final double top;
  final SemesterActionPlaces actions;
  final List<SemesterResult> semesters;
  final String? chosen;
  final ValueChanged<String> onPick;
  final ValueChanged<Term> onAdd;
  final ValueChanged<String> onRemove;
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
  late String? _chosen = widget.route.chosen;

  // without a semester there is nothing to choose from yet
  late bool _isAdding = widget.route.semesters.isEmpty;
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

  void _leave(VoidCallback then) {
    _closing?.cancel();
    if (!widget.route.isCurrent) return;
    Navigator.pop(context);
    then();
  }

  void _setAdding(bool isAdding) {
    _closing?.cancel();
    setState(() => _isAdding = isAdding);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final chosen = _chosen;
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
                  // the page above gives no height, the panel is as tall as its content
                  child: SheetMorph(child: _isAdding ? _form() : _line()),
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: SemesterActions(
            places: widget.route.actions,
            shown: _shown,
            turn: widget.animation,
            isAway: _isAdding,
            onAdd: () => _setAdding(true),
            onRemove: chosen == null
                ? null
                : () => _leave(() => widget.route.onRemove(chosen)),
          ),
        ),
      ],
    );
  }

  Widget _form() {
    final semesters = widget.route.semesters;
    return TermForm(
      key: const ValueKey('form'),
      newest: semesters.map((s) => Term.parse(s.name)).nonNulls.firstOrNull,
      onAdd: (term) => _leave(() => widget.route.onAdd(term)),
      onBack: semesters.isEmpty ? null : () => _setAdding(false),
    );
  }

  Widget _line() => Padding(
    key: const ValueKey('line'),
    padding: const EdgeInsets.only(bottom: NumerSpace.sm),
    child: SemesterLine(
      semesters: widget.route.semesters,
      chosen: _chosen ?? '',
      drawn: _shown,
      onPick: _pick,
      onSettled: _settle,
    ),
  );
}
