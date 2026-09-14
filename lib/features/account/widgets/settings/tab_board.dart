import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/navigation/tab_order.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/jiggle.dart';

import 'tab_board_places.dart';

const _heldScale = 1.15;

// a tab is far smaller than a widget of home, so it has to turn further
const _swayFactor = 3.0;

// the bar itself, its tabs are dragged along it and thrown into the bucket below
class TabBoard extends StatefulWidget {
  const TabBoard({
    super.key,
    required this.tabs,
    required this.shown,
    required this.hidden,
    required this.onChanged,
  });

  final Map<String, TabChoice> tabs;
  final List<String> shown;
  final List<String> hidden;
  final void Function(List<String> shown, List<String> hidden) onChanged;

  @override
  State<TabBoard> createState() => _TabBoardState();
}

class _TabBoardState extends State<TabBoard> with TickerProviderStateMixin {
  late final _jiggle = Jiggle(this);
  final _sways = <String, JiggleSway>{};

  // only while a tab is held
  TabBoardPlaces? _draft;
  Offset _center = Offset.zero;
  String? _held;

  // it stays above the others on its way to its place
  String? _top;
  double _width = 0;

  TabBoardPlaces get _places =>
      _draft ?? TabBoardPlaces(widget.shown, widget.hidden, _width);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _jiggle.set(on: !MediaQuery.disableAnimationsOf(context));
  }

  @override
  void dispose() {
    _jiggle.dispose();
    super.dispose();
  }

  Drag? _lift(String id) {
    if (_held != null) return null;
    HapticFeedback.mediumImpact();
    setState(() {
      _draft = _places;
      _center = _places.of(id).center;
      _held = _top = id;
    });
    return _TabDrag(onMove: _move, onEnd: _drop);
  }

  void _move(Offset delta) {
    final held = _held;
    if (!mounted || held == null) return;
    final before = _places;
    final next = before.holding(held, _center + delta);
    if (!listEquals(before.shown, next.shown) ||
        !listEquals(before.hidden, next.hidden)) {
      HapticFeedback.selectionClick();
    }
    setState(() {
      _center += delta;
      _draft = next;
    });
  }

  void _drop({required bool isKept}) {
    if (!mounted) return;
    final places = _places;
    setState(() {
      _draft = null;
      _held = null;
    });
    if (isKept) _apply(places);
  }

  void _apply(TabBoardPlaces? places) {
    if (places != null) widget.onChanged(places.shown, places.hidden);
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: TabBoardPlaces.height,
    child: LayoutBuilder(
      builder: (context, constraints) {
        _width = constraints.maxWidth;
        final places = _places;
        final ids = [...places.shown, ...places.hidden];
        // the one on top is painted last
        if (ids.remove(_top)) ids.add(_top!);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fromRect(rect: places.bar, child: const _BarGround()),
            Positioned.fromRect(
              rect: places.bucket,
              child: _Bucket(isEmpty: places.hidden.isEmpty),
            ),
            for (final id in ids) _tab(context, places, id),
          ],
        );
      },
    ),
  );

  Widget _tab(BuildContext context, TabBoardPlaces places, String id) {
    final isHeld = id == _held;
    final slot = places.of(id);
    final rect = isHeld
        ? Rect.fromCenter(
            center: _center,
            width: slot.width,
            height: slot.height,
          )
        : slot;
    return AnimatedPositioned.fromRect(
      key: ValueKey(id),
      rect: rect,
      duration: isHeld
          ? Duration.zero
          : NumerMotion.of(context, NumerMotion.slow),
      curve: NumerMotion.enter,
      child: _spoken(
        places,
        id,
        child: RawGestureDetector(
          behavior: HitTestBehavior.opaque,
          gestures: _gestures(id),
          child: AnimatedScale(
            scale: isHeld ? _heldScale : 1,
            duration: NumerMotion.of(context, NumerMotion.fast),
            child: _swaying(id, _face(id)),
          ),
        ),
      ),
    );
  }

  Widget _face(String id) {
    final tab = widget.tabs[id]!;
    return NumerTabSlot(
      item: NumerTabItem(
        label: tab.label,
        icon: tab.icon,
        selectedIcon: tab.selectedIcon,
      ),
      selected: id == _held,
    );
  }

  Widget _swaying(String id, Widget child) {
    final sway = _sways[id] ??= JiggleSway.random(
      const Size.square(NumerTabBar.height),
    );
    return AnimatedBuilder(
      animation: _jiggle,
      builder: (context, child) => Transform.rotate(
        angle: id == _held
            ? 0
            : sway.angleAt(_jiggle.seconds) * _jiggle.amount * _swayFactor,
        child: child,
      ),
      child: child,
    );
  }

  // it wins over the drag that closes the pop-up
  Map<Type, GestureRecognizerFactory> _gestures(String id) => {
    ImmediateMultiDragGestureRecognizer:
        GestureRecognizerFactoryWithHandlers<
          ImmediateMultiDragGestureRecognizer
        >(
          ImmediateMultiDragGestureRecognizer.new,
          (recognizer) => recognizer.onStart = (_) => _lift(id),
        ),
  };

  // every drag has a spoken way
  Widget _spoken(TabBoardPlaces places, String id, {required Widget child}) {
    final l10n = AppLocalizations.of(context)!;
    final isShown = places.shown.contains(id);
    final ways = {
      l10n.homeMoveEarlier: places.moved(id, -1),
      l10n.homeMoveLater: places.moved(id, 1),
      isShown ? l10n.tabHide : l10n.tabShow: places.switched(id),
    };
    return Semantics(
      container: true,
      label: widget.tabs[id]!.label,
      value: isShown ? null : l10n.tabsHidden,
      excludeSemantics: true,
      customSemanticsActions: {
        for (final MapEntry(:key, :value) in ways.entries)
          if (value != null)
            CustomSemanticsAction(label: key): () => _apply(value),
      },
      child: child,
    );
  }
}

class _TabDrag extends Drag {
  _TabDrag({required this.onMove, required this.onEnd});

  final ValueChanged<Offset> onMove;
  final void Function({required bool isKept}) onEnd;

  @override
  void update(DragUpdateDetails details) => onMove(details.delta);

  @override
  void end(DragEndDetails details) => onEnd(isKept: true);

  @override
  void cancel() => onEnd(isKept: false);
}

class _BarGround extends StatelessWidget {
  const _BarGround();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(NumerTabBar.height / 2),
        border: Border.all(color: scheme.outlineVariant),
      ),
    );
  }
}

class _Bucket extends StatelessWidget {
  const _Bucket({required this.isEmpty});

  final bool isEmpty;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(NumerRadius.tile),
    ),
    child: Center(
      child: AnimatedOpacity(
        opacity: isEmpty ? 1 : 0,
        duration: NumerMotion.of(context, NumerMotion.base),
        child: ExcludeSemantics(
          child: Text(
            AppLocalizations.of(context)!.tabsHidden,
            style: context.text.label,
          ),
        ),
      ),
    ),
  );
}
