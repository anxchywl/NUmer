import 'package:flutter/material.dart';

const double _closeAt = 48;

// a whole sheet in one scroll, nothing pinned, a pull past its top closes it
class NumerSheetScroll extends StatefulWidget {
  const NumerSheetScroll({
    super.key,
    this.controller,
    this.padding,
    required Widget this.child,
  }) : slivers = null;

  const NumerSheetScroll.slivers({
    super.key,
    this.controller,
    required List<Widget> this.slivers,
  }) : child = null,
       padding = null;

  final ScrollController? controller;
  final EdgeInsetsGeometry? padding;
  final Widget? child;
  final List<Widget>? slivers;

  @override
  State<NumerSheetScroll> createState() => _NumerSheetScrollState();
}

class _NumerSheetScrollState extends State<NumerSheetScroll> {
  bool _isPulled = false;

  bool _follow(ScrollNotification event) {
    if (event.depth != 0 || event.metrics.axis != Axis.vertical) return false;
    if (event is ScrollUpdateNotification && event.dragDetails != null) {
      _isPulled = event.metrics.pixels < -_closeAt;
    } else if (_isPulled) {
      _isPulled = false;
      if (ModalRoute.isCurrentOf(context) ?? false) Navigator.pop(context);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => NotificationListener(
    onNotification: _follow,
    child: widget.slivers != null
        ? CustomScrollView(
            primary: false,
            controller: widget.controller,
            physics: const BouncingScrollPhysics(),
            shrinkWrap: true,
            slivers: widget.slivers!,
          )
        : SingleChildScrollView(
            primary: false,
            controller: widget.controller,
            padding: widget.padding,
            // on android too, or there is nothing to pull
            physics: const BouncingScrollPhysics(),
            child: widget.child,
          ),
  );
}
