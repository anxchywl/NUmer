import 'package:flutter/material.dart';

import '../tokens/numer_text.dart';
import '../tokens/numer_tile_text.dart';
import 'numer_page_bar.dart';
import 'numer_search_header.dart';

const _maxTitleScale = 1.3;

// a pushed page whose header scrolls away with it
class NumerScrollPage extends StatelessWidget {
  const NumerScrollPage({
    super.key,
    required this.title,
    required this.slivers,
    this.actions = const [],
    this.search,
    this.scrollKey,
    this.onRefresh,
    this.bottomBar,
  });

  final Widget title;
  final List<Widget> slivers;
  final List<Widget> actions;

  // its icon stands before the actions and grows into a field
  final NumerSearch? search;
  final Key? scrollKey;
  final RefreshCallback? onRefresh;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    final onRefresh = this.onRefresh;
    final page = CustomScrollView(
      key: scrollKey,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: onRefresh == null ? null : const AlwaysScrollableScrollPhysics(),
      slivers: [
        NumerPageBar(title: title, actions: actions, search: search),
        ...slivers,
      ],
    );
    return Scaffold(
      body: onRefresh == null
          ? page
          : RefreshIndicator(
              edgeOffset: MediaQuery.paddingOf(context).top + kToolbarHeight,
              onRefresh: onRefresh,
              child: page,
            ),
      bottomNavigationBar: bottomBar,
    );
  }
}

// gets smaller instead of losing its end
class NumerFittedTitle extends StatelessWidget {
  const NumerFittedTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: _maxTitleScale,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(title, style: context.text.pageTitle),
    ),
  );
}
