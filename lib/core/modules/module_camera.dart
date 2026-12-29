import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/core/identity/module_session.dart';

import 'module_look.dart';
import 'module_shots.dart';

// the part of the screen the campus panel has room for
const moduleShotAspect = 0.9;

const _settle = Duration(milliseconds: 1500);
const _tries = 6;
const _shotWidth = 720.0;

// remembers how the open module looks, for its panel on campus
class ModuleCamera extends StatefulWidget {
  const ModuleCamera({super.key, required this.id, required this.child});

  final String id;

  final Widget child;

  @override
  State<ModuleCamera> createState() => _ModuleCameraState();
}

class _ModuleCameraState extends State<ModuleCamera> {
  final _boundary = GlobalKey();
  ModalRoute<Object?>? _route;
  Timer? _timer;
  bool _isVisible = false;

  // the account it was opened for, a picture never goes to another one
  late final _uid = context.read<ModuleSession?>()?.currentUid;
  late String _look;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _uid;
    _look = moduleLookOf(context);
    final route = ModalRoute.of(context);
    if (route != _route) {
      _route = route;
      // it is still on screen while it leaves
      unawaited(route?.popped.then((_) => _shoot()));
    }
    final isVisible = TickerMode.of(context);
    if (isVisible == _isVisible) return;
    _isVisible = isVisible;
    _timer?.cancel();
    if (isVisible) _wait(_tries);
  }

  bool _has(bool Function(Element) test) {
    var isFound = false;
    void visit(Element element) {
      if (isFound || (isFound = test(element))) return;
      element.visitChildren(visit);
    }

    _boundary.currentContext?.visitChildElements(visit);
    return isFound;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _wait(int tries) => _timer = Timer(_settle, () async {
    if (_route?.isCurrent == false || !await _shoot()) {
      if (mounted && _isVisible && tries > 1) _wait(tries - 1);
    }
  });

  Future<bool> _shoot() async {
    if (!mounted) return false;
    final shots = context.read<ModuleShots?>();
    final session = context.read<ModuleSession?>();
    final uid = _uid;
    if (shots == null || session == null || uid == null) return true;
    WidgetsBinding.instance.scheduleFrame();
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return false;
    final top = _topOfContent();
    final boundary = _boundary.currentContext?.findRenderObject();
    if (top == null || boundary is! RenderRepaintBoundary) return false;
    final look = _look;
    final png = await _picture(boundary, top);
    if (png == null || !session.isCurrent(uid)) return false;
    await shots.put(uid, widget.id, look, png);
    return true;
  }

  Future<Uint8List?> _picture(RenderRepaintBoundary page, double top) async {
    final scale = _shotWidth / page.size.width;
    final whole = await page.toImage(pixelRatio: scale);
    final size = Size(_shotWidth, _shotWidth * moduleShotAspect);
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawImage(whole, Offset(0, -top * scale), Paint());
    final picture = recorder.endRecording();
    final image = await picture.toImage(
      size.width.round(),
      size.height.round(),
    );
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    for (final used in [whole, image]) {
      used.dispose();
    }
    picture.dispose();
    return data?.buffer.asUint8List();
  }

  // where the page starts under its header, null while it is not worth a picture
  double? _topOfContent() {
    if (_has(_isUnfinished)) return null;
    double? top;
    _has((element) {
      if (element.widget is! SliverAppBar) return false;
      final header = element.findRenderObject();
      if (header is RenderSliver) top = header.geometry?.paintExtent;
      return top != null;
    });
    return top;
  }

  static bool _isLoading(Element element) => switch (element.widget) {
    NumerSkeleton() || NumerPending() || ProgressIndicator() => true,
    _ => false,
  };

  static bool _isUnfinished(Element element) => switch (element.widget) {
    NumerErrorState() || NumerEmptyState() => true,
    // a search is open
    EditableText() => true,
    // the content is on its way in or out
    SliverFadeTransition(:final opacity) when opacity.value < 1 => true,
    Scrollable(:final axisDirection) =>
      axisDirectionToAxis(axisDirection) == Axis.vertical &&
          _isScrolled(element),
    _ => _isLoading(element),
  };

  static bool _isScrolled(Element element) {
    final state = (element as StatefulElement).state as ScrollableState;
    return state.position.hasPixels && state.position.pixels.abs() > 1;
  }

  @override
  Widget build(BuildContext context) =>
      RepaintBoundary(key: _boundary, child: widget.child);
}
