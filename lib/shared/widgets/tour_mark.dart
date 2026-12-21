import 'package:flutter/widgets.dart';

class TourTargets {
  final _marks = <String, Set<BuildContext>>{};

  BuildContext? target(String id) => _marks[id]?.lastOrNull;

  void _register(String id, BuildContext context) =>
      (_marks[id] ??= {}).add(context);

  void _remove(String id, BuildContext context) {
    final contexts = _marks[id]!;
    contexts.remove(context);
    if (contexts.isEmpty) _marks.remove(id);
  }
}

class TourMarkScope extends InheritedWidget {
  const TourMarkScope({super.key, required this.targets, required super.child});

  final TourTargets targets;

  static TourMarkScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TourMarkScope>();

  @override
  bool updateShouldNotify(TourMarkScope oldWidget) =>
      targets != oldWidget.targets;
}

class TourMark extends StatelessWidget {
  const TourMark(this.id, {super.key, required this.child});

  final String id;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = TourMarkScope.maybeOf(context);
    return scope == null
        ? child
        : _MarkedTarget(
            key: ValueKey((scope.targets, id)),
            targets: scope.targets,
            id: id,
            child: child,
          );
  }
}

class _MarkedTarget extends StatefulWidget {
  const _MarkedTarget({
    super.key,
    required this.targets,
    required this.id,
    required this.child,
  });

  final TourTargets targets;
  final String id;
  final Widget child;

  @override
  State<_MarkedTarget> createState() => _MarkedTargetState();
}

class _MarkedTargetState extends State<_MarkedTarget> {
  @override
  void activate() {
    super.activate();
    widget.targets._register(widget.id, context);
  }

  @override
  void initState() {
    super.initState();
    widget.targets._register(widget.id, context);
  }

  @override
  void deactivate() {
    widget.targets._remove(widget.id, context);
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
