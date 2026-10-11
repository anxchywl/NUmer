import 'package:flutter/material.dart';

import 'numer_sheet_question.dart';

// inside a sheet with steps, back goes one step back and a tap outside closes
class NumerSheetStepsScope extends StatefulWidget {
  const NumerSheetStepsScope({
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
  State<NumerSheetStepsScope> createState() => _SheetStepsScopeState();
}

class _SheetStepsScopeState extends State<NumerSheetStepsScope> {
  // the barrier asks to close the same way the back button does
  bool _isTapOutside = false;

  void _onPop(bool didPop, {required bool isAsking}) {
    final onBack = widget.onBack;
    // without a step to go back to, whatever stopped the sheet answers itself
    if (didPop || isAsking || widget.isBusy || onBack == null) return;
    _isTapOutside ? Navigator.of(context).pop() : onBack();
  }

  @override
  Widget build(BuildContext context) {
    // read before the answer to the question changes it
    final isAsking = NumerSheetQuestionHost.isAskingOf(context);
    return TapRegion(
      // a tap in a dialog above the sheet is not a tap beside it
      onTapOutside: (_) =>
          _isTapOutside = ModalRoute.isCurrentOf(context) ?? false,
      onTapInside: (_) => _isTapOutside = false,
      child: PopScope(
        canPop: widget.onBack == null && !widget.isBusy,
        onPopInvokedWithResult: (didPop, _) =>
            _onPop(didPop, isAsking: isAsking),
        child: widget.child,
      ),
    );
  }
}
