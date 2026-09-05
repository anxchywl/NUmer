import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

const _sidePadding = 18.0;
const _maxTitleScale = 1.3;

// a pushed page of the tab, a line parts the bar from what scrolled under it
class GroupsPage extends StatefulWidget {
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
  State<GroupsPage> createState() => _GroupsPageState();
}

class _GroupsPageState extends State<GroupsPage> {
  bool _isScrolled = false;

  bool _onScroll(ScrollUpdateNotification update) {
    final isScrolled = update.depth == 0 && update.metrics.extentBefore > 0;
    if (update.depth == 0 && isScrolled != _isScrolled) {
      setState(() => _isScrolled = isScrolled);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: MediaQuery.withClampedTextScaling(
          maxScaleFactor: _maxTitleScale,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(widget.title, style: context.text.pageTitle),
          ),
        ),
        actions: [
          ...widget.actions,
          const SizedBox(width: NumerSpace.xs),
        ],
        shape: Border(
          bottom: BorderSide(
            color: _isScrolled ? scheme.outlineVariant : scheme.surface,
          ),
        ),
      ),
      body: NotificationListener<ScrollUpdateNotification>(
        onNotification: _onScroll,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            const SliverToBoxAdapter(child: SizedBox(height: NumerSpace.md)),
            for (final sliver in widget.slivers)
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
        ),
      ),
    );
  }
}

// closes the page of this context with whatever it opened, and never the page under it
void closeGroupsPage<T>(BuildContext context, [T? result]) {
  final route = ModalRoute.of(context);
  if (route == null || !route.isActive) return;
  Navigator.of(context)
    ..popUntil((other) => identical(other, route))
    ..pop(result);
}
