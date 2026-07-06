import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'home_tour.dart';

const _titleGap = 6.0;
const _balanceSteps = 8;

class HomeTourTip {
  const HomeTourTip(this.title, this.body);

  factory HomeTourTip.of(
    AppLocalizations l10n,
    (HomeTourStep, bool) told, {
    bool hint = false,
  }) => switch (told) {
    (HomeTourStep.streak, _) => HomeTourTip(
      l10n.homeTourStreakTitle,
      l10n.homeTourStreakBody,
    ),
    (HomeTourStep.widgets, _) => HomeTourTip(
      l10n.homeTourWidgetsTitle,
      l10n.homeTourWidgetsBody,
    ),
    (HomeTourStep.move, false) => HomeTourTip(
      l10n.homeTourHoldTitle,
      hint ? l10n.homeTourKeepHolding : l10n.homeTourHoldBody,
    ),
    (HomeTourStep.move, true) => HomeTourTip(
      l10n.homeTourMoveTitle,
      hint ? l10n.homeTourNotMoved : l10n.homeTourMoveBody,
    ),
    (HomeTourStep.add, _) => HomeTourTip(
      l10n.homeTourAddTitle,
      l10n.homeTourAddBody,
    ),
  };

  final String title;
  final String body;
}

TextStyle homeTourTitleStyle(BuildContext context) =>
    _bold(context, context.text.heading);

TextStyle homeTourBodyStyle(BuildContext context) => _bold(
  context,
  context.text.item.copyWith(
    fontWeight: FontWeight.w400,
    color: Theme.of(context).colorScheme.onSurfaceVariant,
  ),
);

// text turns bold with this setting, so it has to be measured bold
TextStyle _bold(BuildContext context, TextStyle style) =>
    MediaQuery.boldTextOf(context)
    ? style.copyWith(fontWeight: FontWeight.w700)
    : style;

TextPainter _painter(
  BuildContext context,
  String text,
  TextStyle style, [
  TextScaler? scaler,
]) => TextPainter(
  text: TextSpan(text: text, style: style),
  textDirection: Directionality.of(context),
  textScaler: scaler ?? MediaQuery.textScalerOf(context),
);

// room for every text the step can show, so the bubble keeps its size
double homeTourTextHeight(
  BuildContext context,
  (HomeTourStep, bool) told,
  double width,
  TextScaler scaler,
) {
  final l10n = AppLocalizations.of(context)!;
  double tallest(String Function(HomeTourTip) pick, TextStyle style) => [
    for (final hint in [false, true])
      _height(
        context,
        pick(HomeTourTip.of(l10n, told, hint: hint)),
        style,
        width,
        scaler,
      ),
  ].reduce((a, b) => a > b ? a : b);

  return tallest((tip) => tip.title, homeTourTitleStyle(context)) +
      _titleGap +
      tallest((tip) => tip.body, homeTourBodyStyle(context));
}

double _height(
  BuildContext context,
  String text,
  TextStyle style,
  double width,
  TextScaler scaler,
) {
  final painter = _painter(context, text, style, scaler)
    ..layout(maxWidth: width);
  final height = painter.height.ceilToDouble();
  painter.dispose();
  return height;
}

// centred lines of about the same length, on as few lines as the width allows
class BalancedText extends StatelessWidget {
  const BalancedText(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Center(
      heightFactor: 1,
      child: SizedBox(
        width: _width(context, box.maxWidth),
        child: Text(text, textAlign: TextAlign.center, style: style),
      ),
    ),
  );

  double _width(BuildContext context, double most) {
    final painter = _painter(context, text, style)..layout(maxWidth: most);
    final lines = painter.computeLineMetrics().length;
    var fits = most;
    if (lines > 1) {
      var narrow = most / 2;
      for (var i = 0; i < _balanceSteps; i++) {
        final middle = (narrow + fits) / 2;
        painter.layout(maxWidth: middle);
        // a word wider than the line would be broken in two
        final holds =
            painter.computeLineMetrics().length <= lines &&
            painter.minIntrinsicWidth <= middle;
        holds ? fits = middle : narrow = middle;
      }
    }
    painter.dispose();
    return fits;
  }
}

class HomeTourText extends StatelessWidget {
  const HomeTourText({super.key, required this.tip});

  final HomeTourTip tip;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      BalancedText(tip.title, style: homeTourTitleStyle(context)),
      const SizedBox(height: _titleGap),
      BalancedText(tip.body, style: homeTourBodyStyle(context)),
    ],
  );
}
