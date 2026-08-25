import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

// the title of a pushed page, with what it is limited to under it
class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {super.key, this.scope});

  final String title;
  final String? scope;

  @override
  Widget build(BuildContext context) {
    final scope = this.scope;
    if (scope == null) return Text(title);
    // two lines of large text are taller than the bar, which sets no limit
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: kToolbarHeight),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title),
            Text(scope, style: context.text.label),
          ],
        ),
      ),
    );
  }
}
