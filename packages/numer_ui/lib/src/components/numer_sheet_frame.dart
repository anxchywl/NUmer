import 'package:flutter/material.dart';

import '../tokens/numer_space.dart';
import 'numer_sheet_scroll.dart';

// a sheet that brings its own title, all of it scrolls above the keyboard
class NumerSheetFrame extends StatelessWidget {
  const NumerSheetFrame({super.key, required this.child});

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
