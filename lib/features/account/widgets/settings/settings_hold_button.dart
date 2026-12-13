import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

const double _height = 52;

class HoldToConfirmButton extends StatefulWidget {
  const HoldToConfirmButton({
    super.key,
    required this.label,
    required this.onConfirmed,
    this.holdDuration = const Duration(seconds: 5),
  });

  final String label;

  // false rearms the button for another hold
  final Future<bool> Function() onConfirmed;
  final Duration holdDuration;

  @override
  State<HoldToConfirmButton> createState() => _HoldToConfirmButtonState();
}

class _HoldToConfirmButtonState extends State<HoldToConfirmButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _confirmed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.holdDuration,
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_confirmed) _confirm();
    });
  }

  @override
  void didUpdateWidget(covariant HoldToConfirmButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.holdDuration != widget.holdDuration) {
      _controller.duration = widget.holdDuration;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    setState(() => _confirmed = true);
    NumerFeedback.play(NumerTouch.done);
    final done = await widget.onConfirmed();
    if (done || !mounted) return;
    _controller.value = 0;
    setState(() => _confirmed = false);
  }

  void _startHold() {
    if (_confirmed) return;
    _controller.forward(from: _controller.value);
  }

  void _cancelHold() {
    if (_confirmed) return;
    _controller.animateBack(
      0,
      duration: NumerMotion.of(context, NumerMotion.base),
      curve: NumerMotion.exit,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // a screen reader cannot hold, its double tap is the whole answer
    return Semantics(
      button: true,
      label: widget.label,
      onTap: _confirmed ? null : _confirm,
      excludeSemantics: true,
      child: Material(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(NumerRadius.full),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTapDown: _confirmed ? null : (_) => _startHold(),
          onTapUp: _confirmed ? null : (_) => _cancelHold(),
          onTapCancel: _confirmed ? null : _cancelHold,
          child: SizedBox(
            height: _height,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => Stack(
                fit: StackFit.expand,
                children: [
                  _content(context, scheme.onErrorContainer),
                  if (_controller.value > 0) _progress(context, scheme),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // a second copy in the on colour, so the label stays readable as the fill passes
  Widget _progress(BuildContext context, ColorScheme scheme) {
    return ClipRect(
      clipper: _ProgressClipper(_controller.value),
      child: ColoredBox(
        color: scheme.error,
        child: _content(context, scheme.onError),
      ),
    );
  }

  Widget _content(BuildContext context, Color color) {
    return Center(
      child: Text(
        widget.label,
        textAlign: TextAlign.center,
        style: context.text.action.copyWith(color: color),
      ),
    );
  }
}

class _ProgressClipper extends CustomClipper<Rect> {
  const _ProgressClipper(this.progress);

  final double progress;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * progress, size.height);

  @override
  bool shouldReclip(_ProgressClipper oldClipper) =>
      oldClipper.progress != progress;
}
