import 'package:flutter/material.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';

import '../face_text.dart';
import 'gpa_face_data.dart';

const double _gap = NumerSpace.sm;
const double _inset = NumerSpace.lg;

// fills the width when the parts fit and scrolls to the tile edges when not
class GpaStrip extends StatelessWidget {
  const GpaStrip({
    super.key,
    required this.itemWidth,
    required this.scrollable,
    required this.children,
  });

  final double itemWidth;
  final bool scrollable;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final needed = children.length * (itemWidth + _gap) - _gap;
      if (needed <= box.maxWidth - 2 * _inset) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: _inset),
          child: Row(
            spacing: _gap,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final child in children) Expanded(child: child)],
          ),
        );
      }
      return ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: _inset),
        physics: scrollable
            ? _SnapPhysics(itemWidth + _gap)
            : const NeverScrollableScrollPhysics(),
        itemCount: children.length,
        separatorBuilder: (_, _) => const SizedBox(width: _gap),
        itemBuilder: (_, index) =>
            SizedBox(width: itemWidth, child: children[index]),
      );
    },
  );
}

// comes to rest with a part at the left inset
class _SnapPhysics extends ScrollPhysics {
  const _SnapPhysics(this.step, {super.parent});

  final double step;

  @override
  _SnapPhysics applyTo(ScrollPhysics? ancestor) =>
      _SnapPhysics(step, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final free = super.createBallisticSimulation(position, velocity);
    if (position.outOfRange) return free;
    final end = position.maxScrollExtent;
    final rest = free?.x(double.infinity) ?? position.pixels;
    final landing = (rest.isFinite ? rest : position.pixels).clamp(0.0, end);
    final nearest = (landing / step).round() * step;
    // the end is a stop too, or the last part would stay cut off
    final to = nearest > end || end - landing < (nearest - landing).abs()
        ? end
        : nearest;
    if ((to - position.pixels).abs() < toleranceFor(position).distance) {
      return null;
    }
    return NumerSpring.glide.simulate(position.pixels, to, velocity: velocity);
  }
}

class GpaCourseChip extends StatelessWidget {
  const GpaCourseChip({super.key, required this.course, required this.onTap});

  static const double width = 84;
  static const double height = 48;
  static const _nameLength = 8;

  final GpaFaceCourse course;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (fill, ink, quiet) = _colors(context, course);
    return _CoursePart(
      course: course,
      onTap: onTap,
      fill: fill,
      radius: NumerRadius.lg,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(course.letter, style: context.text.heading.copyWith(color: ink)),
          FaceName(
            course.nameIn(_nameLength),
            context.text.label.copyWith(color: quiet),
          ),
        ],
      ),
    );
  }
}

class GpaCourseCard extends StatelessWidget {
  const GpaCourseCard({super.key, required this.course, required this.onTap});

  static const double width = 140;
  static const _nameLength = 10;

  final GpaFaceCourse course;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (fill, ink, quiet) = _colors(context, course);
    return _CoursePart(
      course: course,
      onTap: onTap,
      fill: fill,
      radius: NumerRadius.lg,
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FaceName(
                  course.nameIn(_nameLength),
                  context.text.item.copyWith(color: ink),
                ),
                FaceLine(
                  gpaCredits(context, course.credits),
                  context.text.label.copyWith(
                    color: quiet,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            course.letter,
            style: context.text.pageTitle.copyWith(color: ink),
          ),
        ],
      ),
    );
  }
}

class _CoursePart extends StatelessWidget {
  const _CoursePart({
    required this.course,
    required this.onTap,
    required this.fill,
    required this.radius,
    required this.padding,
    required this.child,
  });

  final GpaFaceCourse course;
  final VoidCallback? onTap;
  final Color fill;
  final double radius;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => NumerPressable(
    onTap: onTap,
    semanticLabel: [
      course.name,
      course.letter,
      gpaCredits(context, course.credits),
    ].join(', '),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Padding(padding: padding, child: child),
    ),
  );
}

(Color, Color, Color) _colors(BuildContext context, GpaFaceCourse course) {
  final scheme = Theme.of(context).colorScheme;
  return course.isBest
      ? (
          scheme.primaryContainer,
          scheme.onPrimaryContainer,
          scheme.onPrimaryContainer,
        )
      : (
          scheme.surfaceContainerHigh,
          scheme.onSurface,
          scheme.onSurfaceVariant,
        );
}

String gpaCredits(BuildContext context, double credits) {
  final whole = credits == credits.roundToDouble();
  return AppLocalizations.of(context)!.homeGpaCredits(
    whole ? credits.toInt() : credits,
    whole ? '${credits.toInt()}' : '$credits',
  );
}
