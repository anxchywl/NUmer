import 'package:flutter/material.dart';

// inside a sheet with steps, back goes one step back and a tap outside closes
class SheetStepsScope extends StatefulWidget {
  const SheetStepsScope({
    super.key,
    required this.onBack,
    this.isBusy = false,
    required this.child,
  });

  // null on the first step, where back closes the sheet
  final VoidCallback? onBack;

  // nothing closes the sheet while it saves
  final bool isBusy;
  final Widget child;

  @override
  State<SheetStepsScope> createState() => _SheetStepsScopeState();
}

class _SheetStepsScopeState extends State<SheetStepsScope> {
  // the barrier asks to close the same way the back button does
  bool _isTapOutside = false;

  void _onPop(bool didPop) {
    final onBack = widget.onBack;
    // without a step to go back to, whatever stopped the sheet answers itself
    if (didPop || widget.isBusy || onBack == null) return;
    _isTapOutside ? Navigator.of(context).pop() : onBack();
  }

  @override
  Widget build(BuildContext context) => TapRegion(
    // a tap in a dialog above the sheet is not a tap beside it
    onTapOutside: (_) =>
        _isTapOutside = ModalRoute.isCurrentOf(context) ?? false,
    onTapInside: (_) => _isTapOutside = false,
    child: PopScope(
      canPop: widget.onBack == null && !widget.isBusy,
      onPopInvokedWithResult: (didPop, _) => _onPop(didPop),
      child: widget.child,
    ),
  );
}
