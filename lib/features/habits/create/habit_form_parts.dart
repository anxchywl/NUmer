import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/choice_mark.dart';
import 'package:numer_app/shared/widgets/spring_value.dart';

import '../widgets/habit_colors.dart';

const _target = 48.0;
const _firstRepeat = Duration(milliseconds: 250);

// letters and digits of any language, spaces, apostrophes and hyphens
final habitNameFormatters = [
  LengthLimitingTextInputFormatter(32),
  FilteringTextInputFormatter.allow(
    RegExp(r"[\p{L}\p{N}\s'\-]", unicode: true),
  ),
];

class HabitLabel extends StatelessWidget {
  const HabitLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: NumerSpace.sm),
    child: Text(
      text,
      style: context.text.labelStrong.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}

class HabitHint extends StatelessWidget {
  const HabitHint(this.text, {super.key, this.textAlign});

  final String text;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: NumerSpace.sm),
    child: Text(
      text,
      textAlign: textAlign,
      style: context.text.item.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w400,
      ),
    ),
  );
}

class HabitChoices extends StatelessWidget {
  const HabitChoices({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: NumerSpace.sm,
    runSpacing: NumerSpace.xs,
    children: children,
  );
}

// one answer of several, a chosen one has a line under it
class HabitChoice extends StatelessWidget {
  const HabitChoice({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.leading,
    this.color,
    this.resting = 0,
  });

  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final Widget? leading;

  // of the line, the accent without one
  final Color? color;

  // how much of the line shows before it is chosen
  final double resting;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = onTap == null
        ? scheme.onSurface.withValues(alpha: 0.38)
        : isSelected
        ? (color == null ? scheme.primary : scheme.onSurface)
        : scheme.onSurfaceVariant;
    final leading = this.leading;
    return NumerPressable(
      selected: isSelected,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: NumerSpace.sm),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: NumerSpace.sm,
          children: [
            ?leading,
            // the line is centred under the words, not under the icon
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _target),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: NumerSpace.md,
                      ),
                      child: AnimatedDefaultTextStyle(
                        duration: NumerMotion.of(context, NumerMotion.fast),
                        style: context.text.itemStrong.copyWith(color: ink),
                        child: Text(label),
                      ),
                    ),
                    Positioned(bottom: NumerSpace.xs, child: _mark()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mark() => SpringValue(
    value: isSelected ? 1 : resting,
    spring: NumerSpring.pop,
    builder: (context, shown) => Transform.scale(
      scaleX: shown.clamp(0, 1.2),
      child: ChoiceMark(color: color),
    ),
  );
}

class HabitDot extends StatelessWidget {
  const HabitDot(this.color, {super.key, this.size = 10});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: isHabitDotFaint(scheme, color)
            ? Border.all(color: scheme.outlineVariant)
            : null,
      ),
    );
  }
}

class HabitField extends StatelessWidget {
  const HabitField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hint,
    this.label,
    this.isNumber = false,
    this.formatters,
    this.onChanged,
    this.onNext,
    this.textAlign = TextAlign.start,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;

  // said for a field whose hint is only a number
  final String? label;
  final bool isNumber;
  final List<TextInputFormatter>? formatters;
  final VoidCallback? onChanged;

  // moves on to the next field instead of closing the keyboard
  final VoidCallback? onNext;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onNext = this.onNext;
    OutlineInputBorder border(BorderSide side) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(NumerRadius.field),
      borderSide: side,
    );
    return Semantics(
      label: label,
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        textAlign: textAlign,
        style: context.text.heading,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        textCapitalization: isNumber
            ? TextCapitalization.none
            : TextCapitalization.sentences,
        textInputAction: onNext == null
            ? TextInputAction.done
            : TextInputAction.next,
        onChanged: (_) => onChanged?.call(),
        // the default would look for the next field, which is folded away
        onEditingComplete: onNext,
        inputFormatters:
            formatters ??
            [
              LengthLimitingTextInputFormatter(5),
              FilteringTextInputFormatter.digitsOnly,
            ],
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: context.text.heading.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w400,
          ),
          filled: true,
          fillColor: scheme.surfaceContainer,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: NumerSpace.xl,
            vertical: 17,
          ),
          border: border(BorderSide.none),
          enabledBorder: border(BorderSide.none),
          focusedBorder: border(BorderSide(color: scheme.primary, width: 2)),
        ),
      ),
    );
  }
}

// steps once for a tap and faster and faster while it is held
class HabitHoldButton extends StatefulWidget {
  const HabitHoldButton({
    super.key,
    required this.label,
    required this.onStep,
    required this.child,
  });

  final String label;
  final VoidCallback? onStep;
  final Widget child;

  @override
  State<HabitHoldButton> createState() => _HabitHoldButtonState();
}

class _HabitHoldButtonState extends State<HabitHoldButton> {
  Timer? _repeat;
  int _count = 0;

  void _step() {
    if (widget.onStep == null) return _stop();
    HapticFeedback.selectionClick();
    widget.onStep!();
  }

  void _start() {
    _count = 0;
    _tick();
  }

  void _tick() {
    _step();
    if (widget.onStep == null) return;
    _count++;
    _repeat = Timer(
      _count > 25
          ? const Duration(milliseconds: 40)
          : _count > 15
          ? const Duration(milliseconds: 80)
          : _count > 5
          ? const Duration(milliseconds: 120)
          : _firstRepeat,
      _tick,
    );
  }

  void _stop() => _repeat?.cancel();

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    excludeFromSemantics: true,
    onLongPressStart: (_) => _start(),
    onLongPressEnd: (_) => _stop(),
    onLongPressCancel: _stop,
    child: NumerPressable(
      semanticLabel: widget.label,
      onTap: widget.onStep == null ? null : _step,
      child: widget.child,
    ),
  );
}
