import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/duration_format.dart';

import '../home_face_frame.dart';
import 'week_face_data.dart';
import 'week_face_view.dart';
import 'week_heat.dart';
import 'week_texts.dart';

const _width = 322.0;
const _cell = 19.0;
const _labelColumn = 20.0;
const _monthRow = 15.0;
const _columnPitch =
    _cell +
    (_width - _labelColumn - weekFaceWeeks * _cell) / (weekFaceWeeks - 1);

class WeekLarge extends StatelessWidget {
  const WeekLarge({
    super.key,
    required this.data,
    required this.texts,
    required this.onOpen,
  });

  final WeekFaceData data;
  final WeekTexts texts;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _hero(context),
      _grid(context),
      if (data.bestDay case final best?) _facts(context, best),
    ],
  );

  Widget _hero(BuildContext context) {
    final text = context.text;
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (data.isFresh)
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              texts.l10n.homeWeekStarts,
              style: text.pageTitle.copyWith(color: colors.onSurface),
            ),
          )
        else
          WeekTotal(data: data, isLarge: true),
        if (data.isFresh ? texts.l10n.homeWeekStudyOnce : texts.difference
            case final line?) ...[
          const SizedBox(height: 2),
          Text(
            line,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.label.copyWith(fontWeight: FontWeight.w400),
          ),
        ],
      ],
    );
  }

  Widget _grid(BuildContext context) {
    final layout = HeatLayout(
      firstDay: 0,
      cell: _cell,
      radius: 6,
      pitch: Offset(_columnPitch, data.bestDay == null ? 33 : 23),
      isByColumn: true,
    );
    final style = context.text.micro;
    final height = layout.sizeFor(data.days.length).height;
    return MediaQuery.withNoTextScaling(
      child: SizedBox(
        height: _monthRow + height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (final (column, name) in _months(context, style))
              Positioned(
                left: _labelColumn + column * _columnPitch,
                top: 0,
                child: Text(name, style: style),
              ),
            for (final (row, letter) in texts.dayLetters.indexed)
              Positioned(
                left: 0,
                width: 14,
                top: _monthRow + row * layout.pitch.dy,
                height: _cell,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(letter, style: style),
                ),
              ),
            Positioned(
              left: _labelColumn,
              top: _monthRow,
              child: WeekHeat(data: data, layout: layout, onTap: onOpen),
            ),
          ],
        ),
      ),
    );
  }

  // a name that would run into the next month is left out
  List<(int, String)> _months(BuildContext context, TextStyle style) {
    final kept = <(int, String)>[];
    var limit = _width - _labelColumn;
    for (final (column, name)
        in texts.monthLabels(0).indexed.toList().reversed) {
      if (name == null) continue;
      final left = column * _columnPitch;
      if (left + _widthOf(context, name, style) > limit) continue;
      kept.add((column, name));
      limit = left - NumerSpace.sm;
    }
    return kept;
  }

  double _widthOf(BuildContext context, String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  Widget _facts(BuildContext context, int best) {
    final top = data.topCourse;
    return Row(
      children: [
        Expanded(
          child: _fact(
            context,
            label: texts.l10n.bestDay,
            value: texts.dayName(best),
            seconds: data.thisWeek[best],
          ),
        ),
        const SizedBox(width: NumerSpace.lg),
        if (top != null)
          Expanded(
            child: _fact(
              context,
              label: texts.l10n.homeWeekTopCourse,
              value: top.name,
              seconds: top.seconds,
              isAtEnd: true,
            ),
          ),
      ],
    );
  }

  Widget _fact(
    BuildContext context, {
    required String label,
    required String value,
    required int seconds,
    bool isAtEnd = false,
  }) {
    final text = context.text;
    final time = formatDuration(texts.l10n, seconds);
    return HomeFaceBounce(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: isAtEnd
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Text(label, maxLines: 1, style: text.label),
          LayoutBuilder(
            builder: (context, box) {
              final scaler = MediaQuery.textScalerOf(context);
              final width =
                  _widthOf(context, value, text.itemStrong) +
                  _widthOf(context, time, text.label);
              final hasRoom = scaler.scale(width) + 6 <= box.maxWidth;
              return Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Flexible(
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.itemStrong,
                    ),
                  ),
                  if (hasRoom) ...[
                    const SizedBox(width: 6),
                    Text(
                      time,
                      style: text.label.copyWith(fontWeight: FontWeight.w400),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
