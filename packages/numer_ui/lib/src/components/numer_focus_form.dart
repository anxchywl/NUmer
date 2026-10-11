import 'package:flutter/material.dart';

import '../tokens/numer_space.dart';
import 'numer_focus_actions.dart';
import 'numer_focus_fold.dart';
import 'numer_sheet_focus_mode.dart';

// a step with fields, while one is typed in only it and done are left
class NumerFocusForm extends StatelessWidget {
  const NumerFocusForm({
    super.key,
    required this.focus,
    required this.doneLabel,
    required this.bar,
    required this.builder,
  });

  final NumerSheetFocusMode focus;
  final String doneLabel;
  final Widget bar;

  // runs again when the focus or the keyboard changes
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    focus.setKeyboardVisible(MediaQuery.viewInsetsOf(context).bottom > 0);
    return ListenableBuilder(
      listenable: focus,
      builder: (context, _) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // the sheet around it animates the height
          NumerFocusFold(
            hidden: focus.hidesChrome,
            animateSize: false,
            child: bar,
          ),
          builder(context),
          Padding(
            padding: EdgeInsets.only(top: focus.isTyping ? NumerSpace.lg : 0),
            child: NumerFocusActions(
              isTyping: focus.isTyping,
              doneLabel: doneLabel,
              onDone: focus.release,
              actions: const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}
