import 'package:flutter/material.dart';

import '../tokens/numer_space.dart';
import 'numer_search_header.dart';
import 'numer_shell_header.dart';
import 'numer_tab_scope.dart';

const _tabRow = 48.0;
const _tabFoot = 20.0;
const _tabStart = 18.0;
const _tabEnd = 10.0;

// the header of a page that scrolls away with it, as a sliver
class NumerPageBar extends StatelessWidget {
  const NumerPageBar({
    super.key,
    required this.title,
    this.actions = const [],
    this.search,
  });

  final Widget title;
  final List<Widget> actions;

  // its icon stands before the actions and grows into a field
  final NumerSearch? search;

  @override
  Widget build(BuildContext context) {
    final tab = NumerTabScope.maybeOf(context);
    if (tab == null) return _bar(actions, end: NumerSpace.xs);
    final media = MediaQuery.of(context);
    // the row stands where the header of every other tab has it
    return MediaQuery(
      data: media.copyWith(
        padding: media.padding.copyWith(
          top: NumerShellHeader.rowTop(media.padding.top),
        ),
      ),
      child: _bar([...actions, tab.trailing], end: _tabEnd, isTab: true),
    );
  }

  Widget _bar(List<Widget> actions, {required double end, bool isTab = false}) {
    final search = this.search;
    return SliverAppBar(
      automaticallyImplyLeading: !isTab,
      toolbarHeight: isTab ? _tabRow : kToolbarHeight,
      titleSpacing: isTab ? _tabStart : 0,
      bottom: isTab
          ? const PreferredSize(
              preferredSize: Size.fromHeight(_tabFoot),
              child: SizedBox(height: _tabFoot),
            )
          : null,
      title: search == null
          ? title
          : NumerSearchHeader(
              search: search,
              title: title,
              actions: actions,
              end: end,
              closes: isTab,
            ),
      actions: [
        if (search == null) ...[...actions, SizedBox(width: end)],
      ],
    );
  }
}
