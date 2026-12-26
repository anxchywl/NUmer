import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../feedback/numer_feedback.dart';
import '../feedback/tap_splash.dart';
import '../tokens/numer_colors.dart';
import '../tokens/numer_radius.dart';
import '../tokens/numer_space.dart';
import '../tokens/numer_text.dart';
import '../tokens/numer_tile_text.dart';
import 'button_press.dart';

const double _off = 0.38;
const double _errorBorderWidth = 2;

// how far apart the channels of a colour are before it has a hue
const double _hueSpread = 0.1;

abstract final class NumerTheme {
  static ThemeData build({
    required Color seed,
    required Brightness brightness,
  }) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      // grey and black have no hue, the usual scheme would make one up
      dynamicSchemeVariant: _hasHue(seed)
          ? DynamicSchemeVariant.tonalSpot
          : DynamicSchemeVariant.neutral,
    );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);

    final text = NumerText.of(base);

    return base.copyWith(
      splashFactory: TapSplash.factory,
      extensions: [
        brightness == Brightness.dark ? NumerColors.dark : NumerColors.light,
      ],
      appBarTheme: _appBarTheme(base),
      inputDecorationTheme: _inputTheme(scheme),
      filledButtonTheme: FilledButtonThemeData(
        style: _buttonStyle(
          scheme,
          ink: scheme.onPrimaryContainer,
          fill: scheme.primaryContainer,
          touch: NumerTouch.button,
          text: text.action,
          height: 52,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: _buttonStyle(
          scheme,
          ink: scheme.onSurfaceVariant,
          text: text.itemStrong,
          height: 48,
        ),
      ),
      // android would add its own click
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          enableFeedback: false,
          splashFactory: const TapSplashFactory(NumerTouch.icon),
        ),
      ),
      bottomSheetTheme: _bottomSheetTheme(scheme),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        disabledElevation: 0,
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
      ),
    );
  }

  static bool _hasHue(Color seed) {
    final channels = [seed.r, seed.g, seed.b];
    return channels.reduce(math.max) - channels.reduce(math.min) > _hueSpread;
  }

  // for a filled button that stays pressed in, like an answer given
  static ButtonStyle chosen(ColorScheme scheme) => ButtonStyle(
    foregroundColor: _ink(scheme, scheme.onPrimary),
    overlayColor: _focus(scheme.onPrimary),
    backgroundBuilder: _soft(scheme.primary),
  );

  // for a filled or a text button that deletes or ends something
  static ButtonStyle destructive(ColorScheme scheme) => ButtonStyle(
    foregroundColor: _ink(scheme, scheme.error),
    overlayColor: _focus(scheme.error),
    backgroundBuilder: _soft(scheme.error.withValues(alpha: 0.12)),
  );

  static ButtonStyle _buttonStyle(
    ColorScheme scheme, {
    required Color ink,
    required TextStyle text,
    required double height,
    Color? fill,
    NumerTouch touch = NumerTouch.tap,
  }) => ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(64, height)),
    shape: const WidgetStatePropertyAll(StadiumBorder()),
    elevation: const WidgetStatePropertyAll(0),
    splashFactory: TapSplashFactory(touch),
    enableFeedback: false,
    backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
    foregroundColor: _ink(scheme, ink),
    overlayColor: _focus(ink),
    textStyle: WidgetStatePropertyAll(text),
    backgroundBuilder: _soft(fill),
  );

  static WidgetStateProperty<Color> _ink(ColorScheme scheme, Color ink) =>
      WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? scheme.onSurface.withValues(alpha: _off)
            : ink,
      );

  // a press shrinks the button, only the keyboard focus tints it
  static WidgetStateProperty<Color> _focus(Color color) =>
      WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.focused) &&
                !states.contains(WidgetState.pressed)
            ? color.withValues(alpha: 0.12)
            : Colors.transparent,
      );

  // the fill is drawn here and not by the button, so it shrinks with the words
  static ButtonLayerBuilder _soft(Color? fill) =>
      (context, states, child) => ButtonPress(
        isDown: states.contains(WidgetState.pressed),
        fill: fill != null && states.contains(WidgetState.disabled)
            ? fill.withValues(alpha: fill.a * _off)
            : fill,
        child: child ?? const SizedBox.shrink(),
      );

  static AppBarTheme _appBarTheme(ThemeData base) {
    final scheme = base.colorScheme;
    // sizes are only merged in by Theme.of, which this style never passes through
    final title = base.typography.englishLike.titleLarge!.merge(
      base.textTheme.titleLarge,
    );
    return AppBarTheme(
      centerTitle: false,
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: title.copyWith(
        fontWeight: FontWeight.w700,
        color: scheme.primary,
      ),
    );
  }

  static InputDecorationThemeData _inputTheme(ColorScheme scheme) {
    OutlineInputBorder border([Color? color]) {
      return _FilledInputBorder(
        borderRadius: BorderRadius.circular(NumerRadius.field),
        borderSide: color == null
            ? BorderSide.none
            : BorderSide(color: color, width: _errorBorderWidth),
      );
    }

    return InputDecorationThemeData(
      filled: true,
      fillColor: scheme.surfaceContainerHighest,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: NumerSpace.lg,
        vertical: NumerSpace.sm,
      ),
      border: border(),
      enabledBorder: border(),
      // the caret and the label say where one types
      focusedBorder: border(),
      errorBorder: border(scheme.error),
      focusedErrorBorder: border(scheme.error),
    );
  }

  static BottomSheetThemeData _bottomSheetTheme(ColorScheme scheme) {
    return BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      modalBackgroundColor: scheme.surfaceContainerLow,
      elevation: 0,
      modalElevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(NumerRadius.xl),
        ),
      ),
    );
  }
}

// material centres a floating label on an outline's top edge, half outside the fill
class _FilledInputBorder extends OutlineInputBorder {
  const _FilledInputBorder({super.borderSide, super.borderRadius});

  static ShapeBorder? _keep(ShapeBorder? border) {
    if (border is! OutlineInputBorder) return border;
    return _FilledInputBorder(
      borderSide: border.borderSide,
      borderRadius: border.borderRadius,
    );
  }

  @override
  bool get isOutline => false;

  @override
  OutlineInputBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
  }) {
    return _FilledInputBorder(
      borderSide: borderSide ?? this.borderSide,
      borderRadius: borderRadius ?? this.borderRadius,
    );
  }

  @override
  OutlineInputBorder scale(double t) => _FilledInputBorder(
    borderSide: borderSide.scale(t),
    borderRadius: borderRadius * t,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      _keep(super.lerpFrom(a, t));

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => _keep(super.lerpTo(b, t));

  // the label sits inside, so the stroke must not open a gap for it
  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0.0,
    double gapPercentage = 0.0,
    TextDirection? textDirection,
  }) {
    super.paint(canvas, rect, textDirection: textDirection);
  }
}
