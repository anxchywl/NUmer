import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

ThemeData buildAppTheme(Color accent, Brightness brightness) {
  return NumerTheme.build(seed: accent, brightness: brightness);
}
