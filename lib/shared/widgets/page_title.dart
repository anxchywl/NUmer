import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

const _rise = Offset(0, 0.3);

// the title of a pushed page, with what it is limited to under it
class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {super.key, this.scope});

  // another one takes its place in motion
  final String title;
  final String? scope;

  @override
  Widget build(BuildContext context) {
    final scope = this.scope;
    if (scope == null) return _title(context);
    // two lines of large text are taller than the bar, which sets no limit
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: kToolbarHeight),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _title(context),
            Text(scope, style: context.text.label),
          ],
        ),
      ),
    );
  }

  Widget _title(BuildContext context) => AnimatedSwitcher(
    duration: NumerMotion.of(context, NumerMotion.slow),
    switchInCurve: NumerMotion.enter,
    switchOutCurve: NumerMotion.exit,
    layoutBuilder: (current, previous) => Stack(
      alignment: AlignmentDirectional.centerStart,
      children: [...previous, ?current],
    ),
    transitionBuilder: (child, animation) => FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween(begin: _rise, end: Offset.zero).animate(animation),
        child: child,
      ),
    ),
    child: Text(title, key: ValueKey(title)),
  );
}
