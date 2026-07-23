import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/figure_text.dart';
import 'package:numer_app/shared/widgets/spring_in.dart';

import '../../grid/home_widget.dart';
import '../home_face_frame.dart';
import 'week_bars.dart';
import 'week_face_data.dart';
import 'week_heat.dart';
import 'week_large.dart';
import 'week_texts.dart';

class WeekFaceView extends StatelessWidget {
  const WeekFaceView({
    super.key,
    required this.data,
    required this.size,
    this.onOpen,
  });

  final WeekFaceData data;
  final HomeWidgetSize size;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final texts = WeekTexts(context, data);
    return HomeFaceFrame(
      size: size,
      onTap: onOpen,
      semanticLabel: texts.semantics,
      child: Padding(
        padding: const EdgeInsets.all(NumerSpace.lg),
        child: switch (size) {
          HomeWidgetSize.small => _small(context, texts),
          HomeWidgetSize.medium => _medium(context, texts),
          HomeWidgetSize.large => WeekLarge(
            data: data,
            texts: texts,
            onOpen: onOpen,
          ),
        },
      ),
    );
  }

  Widget _small(BuildContext context, WeekTexts texts) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(texts.l10n.homeWeekTitle, maxLines: 1, style: context.text.label),
      const SizedBox(height: NumerSpace.xs),
      Expanded(
        child: Align(
          alignment: Alignment.topLeft,
          child: data.isFresh
              ? FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: 138,
                    child: Text(
                      texts.l10n.homeWeekStarts,
                      style: context.text.figureSmall,
                    ),
                  ),
                )
              : WeekTotal(data: data),
        ),
      ),
      ExcludeFocus(
        child: WeekBars(data: data, onOpen: onOpen),
      ),
    ],
  );

  Widget _medium(BuildContext context, WeekTexts texts) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        width: 144,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              texts.l10n.homeWeekTitle,
              maxLines: 1,
              style: context.text.label,
            ),
            const Spacer(),
            if (data.isFresh)
              Text(
                texts.l10n.homeWeekDaysHere,
                maxLines: 2,
                style: context.text.itemStrong,
              )
            else
              WeekTotal(data: data),
            if (data.isFresh ? texts.l10n.homeWeekOnceStudied : texts.difference
                case final line?) ...[
              const SizedBox(height: NumerSpace.xs),
              Text(
                line,
                maxLines: 3,
                style: context.text.label.copyWith(fontWeight: FontWeight.w400),
              ),
            ],
          ],
        ),
      ),
      const Spacer(),
      _Weeks(data: data, texts: texts, onOpen: onOpen),
    ],
  );
}

class WeekTotal extends StatelessWidget {
  const WeekTotal({super.key, required this.data, this.isLarge = false});

  final WeekFaceData data;
  final bool isLarge;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return SpringIn(
      value: data.total.toDouble(),
      builder: (context, seconds) => FigureText(
        parts: durationParts(
          WeekTexts(context, data).l10n,
          seconds.round().clamp(0, 1 << 31),
        ),
        numberStyle: isLarge ? text.figureLarge : text.figure,
        unitStyle: isLarge
            ? text.figureSmall.copyWith(fontWeight: FontWeight.w500)
            : text.heading,
      ),
    );
  }
}

const _rowPitch = 20.0;

// the last six weeks, one row each
class _Weeks extends StatelessWidget {
  const _Weeks({required this.data, required this.texts, this.onOpen});

  final WeekFaceData data;
  final WeekTexts texts;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final layout = HeatLayout(
      firstDay: data.days.length - 6 * 7,
      cell: 16,
      radius: 5,
      pitch: const Offset(_rowPitch, _rowPitch),
      isByColumn: false,
    );
    final style = context.text.micro;
    final months = texts.monthLabels(layout.firstDay);
    return MediaQuery.withNoTextScaling(
      child: SizedBox(
        width: 162,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (final (index, letter) in texts.dayLetters.indexed)
              Positioned(
                left: 24 + index * _rowPitch,
                width: 16,
                top: 0,
                child: Text(letter, textAlign: TextAlign.center, style: style),
              ),
            for (final (index, month) in months.indexed)
              if (month != null)
                Positioned(
                  right: 142,
                  top: 19 + index * _rowPitch,
                  child: Text(month, style: style),
                ),
            Positioned(
              left: 26,
              top: 18,
              child: WeekHeat(data: data, layout: layout, onTap: onOpen),
            ),
          ],
        ),
      ),
    );
  }
}
