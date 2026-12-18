import 'package:flutter/material.dart';

import '../tokens/numer_space.dart';
import '../tokens/numer_motion.dart';
import 'numer_search_header.dart';
import 'numer_shell_header.dart';
import 'numer_tab_scope.dart';

const _tabRow = 48.0;
const _tabFoot = 20.0;
const _tabStart = 18.0;
const _tabEnd = 10.0;
const _backWidth = 56.0;

// the header of a page that scrolls away with it, as a sliver
class NumerPageBar extends StatelessWidget {
  const NumerPageBar({
    super.key,
    required this.title,
    this.actions = const [],
    this.search,
    this.onBack,
  });

  final Widget title;
  final List<Widget> actions;

  // its icon stands before the actions and grows into a field
  final NumerSearch? search;

  // leads out of a state of the page, also on a tab that has no way back
  final VoidCallback? onBack;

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
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: onBack == null ? 0 : 1),
        duration: NumerMotion.of(context, NumerMotion.slow),
        curve: NumerMotion.enter,
        builder: (_, back, _) => _bar(
          [...actions, tab.trailing],
          end: _tabEnd,
          isTab: true,
          back: back,
        ),
      ),
    );
  }

  Widget _bar(
    List<Widget> actions, {
    required double end,
    bool isTab = false,
    double back = 0,
  }) {
    final search = this.search;
    return SliverAppBar(
      automaticallyImplyLeading: !isTab,
      toolbarHeight: isTab ? _tabRow : kToolbarHeight,
      leadingWidth: isTab ? _backWidth * back : null,
      leading: back == 0
          ? null
          : FadeTransition(
              opacity: AlwaysStoppedAnimation(back),
              child: OverflowBox(
                minWidth: _backWidth,
                maxWidth: _backWidth,
                child: BackButton(onPressed: onBack),
              ),
            ),
      titleSpacing: isTab ? _tabStart * (1 - back) : 0,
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
