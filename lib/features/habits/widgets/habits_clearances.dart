import 'package:flutter/material.dart';
import 'package:numer_app/shared/widgets/tab_bar_clearance.dart';

bool isIos(BuildContext context) =>
    Theme.of(context).platform == TargetPlatform.iOS;

// the scaffold already keeps the button above the safe area and its own margin
double fabBottomLift(BuildContext context) =>
    tabBarClearance(context) -
    MediaQuery.viewPaddingOf(context).bottom -
    kFloatingActionButtonMargin;

double iosTopContentClearance(BuildContext context) {
  if (!isIos(context)) return 0;
  return 12;
}
