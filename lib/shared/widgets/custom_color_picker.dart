import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

const _padHeight = 200.0;
const _thumb = 28.0;
const _track = 24.0;

final _hues = [
  for (var hue = 0.0; hue <= 360; hue += 60) _pure(hue == 360 ? 0 : hue),
];
final _stops = [for (var i = 0; i < _hues.length; i++) i / (_hues.length - 1)];

final _white = const HSVColor.fromAHSV(1, 0, 0, 1).toColor();
final _black = const HSVColor.fromAHSV(1, 0, 0, 0).toColor();

Color _pure(double hue) => HSVColor.fromAHSV(1, hue, 1, 1).toColor();

void _paintThumb(Canvas canvas, Offset center, Color color) {
  final circle = Path()
    ..addOval(Rect.fromCircle(center: center, radius: _thumb / 2));
  canvas
    ..drawShadow(circle, _black, 2, false)
    ..drawPath(circle, Paint()..color = _white)
    ..drawCircle(center, _thumb / 2 - 3, Paint()..color = color);
}

// a pad for how strong and light the colour is, over a bar with every hue
class CustomColorPicker extends StatefulWidget {
  const CustomColorPicker({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  final Color initial;
  final ValueChanged<Color> onChanged;

  @override
  State<CustomColorPicker> createState() => _CustomColorPickerState();
}

class _CustomColorPickerState extends State<CustomColorPicker> {
  // kept here, black and white have no hue to come back to
  late HSVColor _color = HSVColor.fromColor(widget.initial);

  void _change(HSVColor color) {
    setState(() => _color = color);
    widget.onChanged(color.toColor());
  }

  void _pick(Offset at, Size size) => _change(
    _color
        .withSaturation((at.dx / size.width).clamp(0, 1))
        .withValue((1 - at.dy / size.height).clamp(0, 1)),
  );

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, _padHeight);
          return RawGestureDetector(
            gestures: {
              _HeldPan: GestureRecognizerFactoryWithHandlers<_HeldPan>(
                _HeldPan.new,
                (pan) => pan
                  ..onDown = ((event) => _pick(event.localPosition, size))
                  ..onUpdate = ((event) => _pick(event.localPosition, size)),
              ),
            },
            child: CustomPaint(size: size, painter: _PadPainter(_color)),
          );
        },
      ),
      const SizedBox(height: NumerSpace.md),
      SliderTheme(
        data: SliderThemeData(
          trackHeight: _track,
          trackShape: const _HueTrack(),
          thumbShape: _HueThumb(_pure(_color.hue)),
          overlayShape: SliderComponentShape.noOverlay,
        ),
        child: SizedBox(
          height: 48,
          child: Slider(
            max: 360,
            value: _color.hue,
            semanticFormatterCallback: (hue) =>
                '${AppLocalizations.of(context)!.hue} ${hue.round()}',
            onChanged: (hue) => _change(_color.withHue(hue)),
          ),
        ),
      ),
    ],
  );
}

// takes the touch at once, a sheet or a list below would move with it
class _HeldPan extends PanGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class _PadPainter extends CustomPainter {
  const _PadPainter(this.color);

  final HSVColor color;

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    final pad = RRect.fromRectAndRadius(
      area,
      const Radius.circular(NumerRadius.lg),
    );
    Paint fade(Offset to, Color from, Color until) =>
        Paint()..shader = ui.Gradient.linear(Offset.zero, to, [from, until]);
    canvas
      ..drawRRect(pad, fade(area.topRight, _white, _pure(color.hue)))
      ..drawRRect(
        pad,
        fade(area.bottomLeft, _black.withValues(alpha: 0), _black),
      );
    const inset = _thumb / 2;
    // the thumb stays on the pad, the edge is still the full value
    _paintThumb(
      canvas,
      Offset(
        (color.saturation * size.width).clamp(inset, size.width - inset),
        ((1 - color.value) * size.height).clamp(inset, size.height - inset),
      ),
      color.toColor(),
    );
  }

  @override
  bool shouldRepaint(_PadPainter old) => old.color != color;
}

class _HueTrack extends RoundedRectSliderTrackShape {
  const _HueTrack();

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isDiscrete = false,
    bool isEnabled = false,
    double additionalActiveTrackHeight = 2,
  }) {
    final hues = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
    );
    final isMirrored = textDirection == TextDirection.rtl;
    context.canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          hues.left - _thumb / 2,
          hues.top,
          hues.right + _thumb / 2,
          hues.bottom,
        ),
        const Radius.circular(NumerRadius.full),
      ),
      Paint()
        ..shader = ui.Gradient.linear(
          isMirrored ? hues.centerRight : hues.centerLeft,
          isMirrored ? hues.centerLeft : hues.centerRight,
          _hues,
          _stops,
        ),
    );
  }
}

class _HueThumb extends SliderComponentShape {
  const _HueThumb(this.color);

  final Color color;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.square(_thumb);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) => _paintThumb(context.canvas, center, color);
}

// every hue in a circle, opens the picker and shows the colour picked in it
class HueCircle extends StatelessWidget {
  const HueCircle({super.key, required this.size, this.picked});

  final double size;
  final Color? picked;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _HueCirclePainter(picked, Theme.of(context).colorScheme.surface),
  );
}

class _HueCirclePainter extends CustomPainter {
  const _HueCirclePainter(this.picked, this.gap);

  final Color? picked;
  final Color gap;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    canvas.drawCircle(
      center,
      radius,
      Paint()..shader = ui.Gradient.sweep(center, _hues, _stops),
    );
    final picked = this.picked;
    if (picked == null) return;
    canvas
      ..drawCircle(center, radius * 0.72, Paint()..color = gap)
      ..drawCircle(center, radius * 0.56, Paint()..color = picked);
  }

  @override
  bool shouldRepaint(_HueCirclePainter old) =>
      old.picked != picked || old.gap != gap;
}
