import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

// a sheet that brings its own title, all of it scrolls above the keyboard
class SheetFrame extends StatelessWidget {
  const SheetFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: NumerSheetScroll(
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            NumerSpace.lg,
            0,
            NumerSpace.lg,
            NumerSpace.lg,
          ),
          child: child,
        ),
      ),
    ),
  );
}
