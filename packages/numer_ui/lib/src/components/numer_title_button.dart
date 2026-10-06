import 'package:flutter/material.dart';
import '../tokens/numer_motion.dart';
import 'numer_pressable.dart';

const _height = 48.0;
const _arrow = 24.0;
const _nudge = 4.0;

// the title of a tab that opens something, the arrow beside it says so
class NumerTitleButton extends StatefulWidget {
  const NumerTitleButton({
    super.key,
    required this.label,
    required this.onTap,
    this.isOpen = false,
    this.leadsAway = false,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback onTap;
  final bool isOpen;

  // to another page, the arrow points there instead of down
  final bool leadsAway;
  final String? semanticLabel;

  @override
  State<NumerTitleButton> createState() => _NumerTitleButtonState();
}

class _NumerTitleButtonState extends State<NumerTitleButton> {
  bool _isHeld = false;

  void _hold(bool isHeld) => setState(() => _isHeld = isHeld);

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _hold(true),
    onPointerUp: (_) => _hold(false),
    onPointerCancel: (_) => _hold(false),
    child: NumerPressable(
      onTap: widget.onTap,
      semanticLabel: widget.semanticLabel,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _height),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              widget.leadsAway ? _forward(context) : _down(context),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _forward(BuildContext context) => AnimatedSlide(
    offset: Offset(_isHeld ? _nudge / _arrow : 0, 0),
    duration: NumerMotion.of(context, NumerMotion.fast),
    curve: NumerMotion.enter,
    child: _icon(context, Icons.chevron_right_rounded),
  );

  Widget _down(BuildContext context) => AnimatedRotation(
    turns: widget.isOpen ? 0.5 : 0,
    duration: NumerMotion.of(context, NumerMotion.slow),
    curve: NumerMotion.enter,
    child: _icon(context, Icons.keyboard_arrow_down_rounded),
  );

  Widget _icon(BuildContext context, IconData icon) =>
      Icon(icon, size: _arrow, color: Theme.of(context).colorScheme.primary);
}
