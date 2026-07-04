import 'package:flutter/material.dart';

import 'package:numer_app/app/launch/launch_controller.dart';

// rebuilds its dependents when the stage changes, not on every frame
class LaunchScope extends InheritedNotifier<ValueNotifier<LaunchStage>> {
  LaunchScope({super.key, required this.controller, required super.child})
    : super(notifier: controller.stage);

  final LaunchController controller;

  static LaunchController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LaunchScope>()?.controller;

  static LaunchController? read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<LaunchScope>()?.controller;

  static LaunchStage stageOf(BuildContext context) =>
      maybeOf(context)?.stage.value ?? LaunchStage.over;
}

// says what a page is once it is built, the newest page counts
class LaunchMarker extends StatefulWidget {
  const LaunchMarker({super.key, required this.view, required this.child});

  final LaunchView? view;
  final Widget child;

  @override
  State<LaunchMarker> createState() => _LaunchMarkerState();
}

class _LaunchMarkerState extends State<LaunchMarker> {
  bool? _isOnTop;

  // a tapped notification can open a page over this one while it is covered
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isOnTop = ModalRoute.isCurrentOf(context) ?? true;
    if (isOnTop == _isOnTop) return;
    _isOnTop = isOnTop;
    _tell();
  }

  @override
  void didUpdateWidget(LaunchMarker old) {
    super.didUpdateWidget(old);
    if (old.view != widget.view) _tell();
  }

  void _tell() {
    if (widget.view == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final view = widget.view;
      if (!mounted || view == null) return;
      final launch = LaunchScope.read(context);
      if (launch == null) return;
      if (view != LaunchView.loading) {
        launch.scheme = Theme.of(context).colorScheme;
      }
      launch.show(_isOnTop! ? view : LaunchView.screen);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
