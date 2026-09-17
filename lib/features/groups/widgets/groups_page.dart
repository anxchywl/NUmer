import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/scroll_page.dart';

const _sidePadding = 18.0;

// a pushed page of the tab
class GroupsPage extends StatelessWidget {
  const GroupsPage({
    super.key,
    required this.title,
    required this.slivers,
    this.actions = const [],
  });

  final String title;
  final List<Widget> slivers;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => ScrollPage(
    title: FittedTitle(title),
    actions: actions,
    slivers: [
      const SliverToBoxAdapter(child: SizedBox(height: NumerSpace.md)),
      for (final sliver in slivers)
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
          sliver: sliver,
        ),
      SliverToBoxAdapter(
        child: SizedBox(
          height: MediaQuery.paddingOf(context).bottom + NumerSpace.xl,
        ),
      ),
    ],
  );
}

// closes the page of this context with whatever it opened, and never the page under it
void closeGroupsPage<T>(BuildContext context, [T? result]) {
  final route = ModalRoute.of(context);
  if (route == null || !route.isActive) return;
  Navigator.of(context)
    ..popUntil((other) => identical(other, route))
    ..pop(result);
}
