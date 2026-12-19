import 'package:flutter/material.dart';

class WholeWordText extends StatelessWidget {
  const WholeWordText(
    this.text, {
    super.key,
    required this.style,
    required this.maxLines,
  });

  final String text;
  final TextStyle style;
  final int maxLines;

  static final _words = RegExp(r'\S+', unicode: true);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final defaults = DefaultTextStyle.of(context);
      var effectiveStyle = defaults.style.merge(style);
      if (MediaQuery.boldTextOf(context)) {
        effectiveStyle = effectiveStyle.copyWith(fontWeight: FontWeight.bold);
      }
      final heightBehavior =
          defaults.textHeightBehavior ??
          DefaultTextHeightBehavior.maybeOf(context);
      final painter = TextPainter(
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        locale: Localizations.maybeLocaleOf(context),
        maxLines: maxLines,
        textHeightBehavior: heightBehavior,
        textWidthBasis: defaults.textWidthBasis,
      );
      final visible = _fit(painter, effectiveStyle, constraints);
      return Text(
        visible,
        style: style,
        maxLines: maxLines,
        softWrap: true,
        overflow: TextOverflow.clip,
        textHeightBehavior: heightBehavior,
      );
    },
  );

  String _fit(TextPainter painter, TextStyle style, BoxConstraints bounds) {
    final title = text.trim();
    var end = 0;
    try {
      for (final word in _words.allMatches(title)) {
        painter.text = TextSpan(
          text: title.substring(0, word.end),
          style: style,
        );
        painter.layout(maxWidth: bounds.maxWidth);
        if (painter.didExceedMaxLines ||
            painter.minIntrinsicWidth > bounds.maxWidth ||
            painter.height > bounds.maxHeight) {
          break;
        }
        end = word.end;
      }
      // a single word wider than the row is better cut than missing
      return end == 0 ? title : title.substring(0, end);
    } finally {
      painter.dispose();
    }
  }
}
