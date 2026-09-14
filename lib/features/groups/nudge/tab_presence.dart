import 'package:flutter/widgets.dart';

import 'package:numer_app/shared/widgets/tab_place.dart';

// tells a state whether it can be seen, tabs stay alive behind others and behind the app
mixin TabPresence<T extends StatefulWidget> on State<T> {
  late final AppLifecycleListener _lifecycle;
  ScrollPosition? _tabs;
  int? _page;
  int? _place;
  bool _isAwake = true;

  void onPresenceChanged();

  bool get isPresent => _isAwake && _isInTab && TickerMode.of(context);

  bool get _isInTab {
    final (tabs, page) = (_tabs, _place ?? _page);
    if (tabs == null || page == null) return true;
    if (!tabs.hasPixels || !tabs.hasViewportDimension) return true;
    // the width changes when the device turns, the number of the tab does not
    return (tabs.pixels / tabs.viewportDimension - page).abs() < 1;
  }

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _wake(false),
      onShow: () => _wake(true),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _findPage());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final place = TabPlace.maybeOf(context);
    if (place != _place) {
      _place = place;
      // the pager follows the new order after this frame
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) onPresenceChanged();
      });
    }
    final tabs = Scrollable.maybeOf(context, axis: Axis.horizontal)?.position;
    if (tabs == _tabs) return;
    _tabs?.removeListener(onPresenceChanged);
    _tabs = tabs?..addListener(onPresenceChanged);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _tabs?.removeListener(onPresenceChanged);
    super.dispose();
  }

  void _wake(bool awake) {
    _isAwake = awake;
    onPresenceChanged();
  }

  // the place of this tab in the pager, known once it is laid out
  void _findPage() {
    if (!mounted) return;
    final scrollable = Scrollable.maybeOf(context, axis: Axis.horizontal);
    final pager = scrollable?.context.findRenderObject();
    final own = context.findRenderObject();
    if (scrollable == null || pager is! RenderBox || own is! RenderBox) return;
    final width = scrollable.position.viewportDimension;
    final left = own.localToGlobal(Offset.zero, ancestor: pager).dx;
    _page = ((scrollable.position.pixels + left) / width).floor();
    onPresenceChanged();
  }
}
