import 'package:flutter/material.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';

import '../../grid/home_widget.dart';
import '../face_text.dart';
import '../home_face_frame.dart';
import 'gpa_course_strip.dart';
import 'gpa_face_data.dart';

class GpaFaceView extends StatelessWidget {
  const GpaFaceView({
    super.key,
    required this.size,
    required this.data,
    this.onOpen,
    this.scrollable = true,
  });

  final HomeWidgetSize size;
  final GpaFaceData data;
  final VoidCallback? onOpen;

  // off in a preview, which sits in a pager of its own
  final bool scrollable;

  @override
  Widget build(BuildContext context) => HomeFaceFrame(
    size: size,
    onTap: onOpen,
    child: switch (size) {
      _ when data.gpa == null => _Empty(data: data),
      HomeWidgetSize.small => _Small(data: data),
      HomeWidgetSize.medium => _Medium(
        data: data,
        onOpen: onOpen,
        scrollable: scrollable,
      ),
      HomeWidgetSize.large => _Large(
        data: data,
        onOpen: onOpen,
        scrollable: scrollable,
      ),
    },
  );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.data});

  final GpaFaceData data;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(NumerSpace.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FaceName(_semester(context, data), _quiet(context)),
        const SizedBox(height: NumerSpace.xs),
        FaceName(
          // a pass or a withdrawal is a grade that has no gpa
          data.courses.isEmpty
              ? AppLocalizations.of(context)!.homeGpaEmpty
              : AppLocalizations.of(context)!.homeGpaNone,
          context.text.item,
          maxLines: 2,
        ),
        const Spacer(),
        if (data.cgpa != null) _Cumulative(data: data),
      ],
    ),
  );
}

class _Small extends StatelessWidget {
  const _Small({required this.data});

  final GpaFaceData data;

  @override
  Widget build(BuildContext context) {
    final note = _targetNote(context, data);
    return Padding(
      padding: const EdgeInsets.all(NumerSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          FaceName(_semester(context, data), _quiet(context)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Figure(
                gpa: data.gpa!,
                style: context.text.figureLarge.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
                letterStyle: context.text.figureSmall,
              ),
              if (note != null) FaceLine(note, _quiet(context)),
            ],
          ),
          if (data.cgpa != null) _Cumulative(data: data),
        ],
      ),
    );
  }
}

class _Medium extends StatelessWidget {
  const _Medium({
    required this.data,
    required this.onOpen,
    required this.scrollable,
  });

  final GpaFaceData data;
  final VoidCallback? onOpen;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final note = _targetNote(context, data);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NumerSpace.lg),
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FaceName(_semester(context, data), _quiet(context)),
                  _Figure(
                    gpa: data.gpa!,
                    style: context.text.figure,
                    letterStyle: context.text.heading,
                  ),
                  if (note != null)
                    FaceLine(note, _quiet(context))
                  else if (data.cgpa != null)
                    _Cumulative(data: data, style: context.text.labelStrong),
                ],
              ),
            ),
          ),
          const SizedBox(height: NumerSpace.sm),
          SizedBox(
            height: GpaCourseChip.height,
            child: GpaStrip(
              itemWidth: GpaCourseChip.width,
              scrollable: scrollable,
              children: [
                for (final course in data.courses)
                  GpaCourseChip(course: course, onTap: onOpen),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Large extends StatelessWidget {
  const _Large({
    required this.data,
    required this.onOpen,
    required this.scrollable,
  });

  static const double _cardsHeight = 152;

  final GpaFaceData data;
  final VoidCallback? onOpen;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final note = _targetNote(context, data);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NumerSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _inset(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FaceName(_semester(context, data), _quiet(context)),
                _Figure(
                  gpa: data.gpa!,
                  style: context.text.figureLarge,
                  letterStyle: context.text.figureSmall,
                ),
                if (note != null) FaceLine(note, _quiet(context)),
              ],
            ),
          ),
          SizedBox(
            height: _cardsHeight,
            child: GpaStrip(
              itemWidth: GpaCourseCard.width,
              scrollable: scrollable,
              children: _pairs(),
            ),
          ),
          _inset(
            Divider(
              height: 1,
              thickness: 1,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          _inset(_facts(context)),
        ],
      ),
    );
  }

  Widget _inset(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
    child: child,
  );

  // two cards a column, a last odd one takes the whole column
  List<Widget> _pairs() => [
    for (var i = 0; i < data.courses.length; i += 2)
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NumerSpace.sm,
        children: [
          for (final course in data.courses.skip(i).take(2))
            Expanded(
              child: GpaCourseCard(course: course, onTap: onOpen),
            ),
        ],
      ),
  ];

  Widget _facts(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = l10n.localeName;
    final (target, cgpa) = (data.target, data.cgpa);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: NumerSpace.sm,
      children: [
        for (final (label, value) in [
          if (target != null) (l10n.homeGpaTarget, formatGpa(locale, target)),
          if (cgpa != null) (l10n.homeGpaCumulative, formatGpa(locale, cgpa)),
          (l10n.homeGpaSemester, gpaCredits(context, data.credits)),
        ])
          Flexible(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FaceLine(label, _quiet(context)),
                  FaceLine(value, context.text.item),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({
    required this.gpa,
    required this.style,
    required this.letterStyle,
  });

  final double gpa;
  final TextStyle style;
  final TextStyle letterStyle;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: NumerSpace.sm,
      children: [
        Text(
          formatGpa(AppLocalizations.of(context)!.localeName, gpa),
          style: style,
        ),
        Text(
          gpaLetter(gpa),
          style: letterStyle.copyWith(
            fontWeight: FontWeight.w500,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

class _Cumulative extends StatelessWidget {
  const _Cumulative({required this.data, this.style});

  final GpaFaceData data;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: NumerSpace.sm,
      children: [
        Text(l10n.homeGpaCumulative, style: _quiet(context)),
        Text(
          formatGpa(l10n.localeName, data.cgpa!),
          style: (style ?? context.text.itemStrong).copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

TextStyle _quiet(BuildContext context) =>
    context.text.label.copyWith(fontWeight: FontWeight.w400);

// a semester carried over from an older store has no name
String _semester(BuildContext context, GpaFaceData data) =>
    data.semester.isEmpty
    ? AppLocalizations.of(context)!.moduleGradusTitle
    : data.semester;

String? _targetNote(BuildContext context, GpaFaceData data) {
  final over = data.overTarget;
  if (over == null) return null;
  final l10n = AppLocalizations.of(context)!;
  if (over == 0) return l10n.homeGpaOnTarget;
  final gap = formatGpa(l10n.localeName, over.abs() / 100);
  return over > 0 ? l10n.homeGpaAboveTarget(gap) : l10n.homeGpaBelowTarget(gap);
}
