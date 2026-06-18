import 'package:flutter/widgets.dart';
import 'package:numer_ui/numer_ui.dart';

// the tab bar floats over the page, so scroll views end above it
double tabBarClearance(BuildContext context) =>
    NumerTabBar.topOf(context) + NumerSpace.md;
