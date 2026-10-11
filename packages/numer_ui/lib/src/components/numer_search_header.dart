import 'package:flutter/material.dart';

import '../tokens/numer_motion.dart';
import '../tokens/numer_radius.dart';
import '../tokens/numer_space.dart';
import '../tokens/numer_spring.dart';
import '../tokens/numer_text.dart';
import '../tokens/numer_tile_text.dart';
import 'numer_icon_action.dart';
import 'numer_presence.dart';
import 'numer_spring_value.dart';

const _side = 48.0;
const _textStart = 44.0;
const _titleShift = 24.0;
const _focusLine = 2.0;

// how far the field is open when its text starts to show
const _textFrom = 0.4;

// what a header needs to turn its search icon into a field
class NumerSearch {
  const NumerSearch({
    required this.isOpen,
    required this.controller,
    required this.focus,
    required this.tooltip,
    required this.hint,
    required this.onOpen,
    this.isAvailable = true,
    this.maxLength,
    this.onSubmitted,
  });

  final bool isOpen;
  final TextEditingController controller;
  final FocusNode focus;
  final String tooltip;
  final String hint;
  final VoidCallback onOpen;

  // false fades the icon out and leaves its place
  final bool isAvailable;
  final int? maxLength;
  final ValueChanged<String>? onSubmitted;
}

// the field grows out of the search icon over the title and folds back into it
class NumerSearchHeader extends StatefulWidget {
  const NumerSearchHeader({
    super.key,
    required this.search,
    required this.title,
    required this.actions,
    this.end = NumerSpace.xs,
    this.closes = false,
  });

  final NumerSearch search;
  final Widget title;

  // stand after the search icon
  final List<Widget> actions;

  // the room after the last action
  final double end;

  // a page without an arrow of its own turns the icon into one while the field is open
  final bool closes;

  @override
  State<NumerSearchHeader> createState() => _NumerSearchHeaderState();
}

class _NumerSearchHeaderState extends State<NumerSearchHeader> {
  @override
  void initState() {
    super.initState();
    if (widget.search.isOpen) _focus();
  }

  @override
  void didUpdateWidget(NumerSearchHeader old) {
    super.didUpdateWidget(old);
    if (widget.search.isOpen == old.search.isOpen) return;
    widget.search.isOpen ? _focus() : widget.search.focus.unfocus();
  }

  // the field is only there after this frame
  void _focus() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && widget.search.isOpen) widget.search.focus.requestFocus();
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    height: kToolbarHeight,
    child: LayoutBuilder(
      builder: (context, box) => NumerSpringValue(
        value: widget.search.isOpen ? 1 : 0,
        spring: NumerSpring.glide,
        builder: (context, value) =>
            _stack(context, box.maxWidth, value.clamp(0, 1).toDouble()),
      ),
    ),
  );

  Widget _stack(BuildContext context, double width, double open) {
    final iconEnd = widget.end + widget.actions.length * _side;
    final fieldWidth = width - NumerSpace.md;
    return Stack(
      alignment: Alignment.center,
      children: [
        _behind(open),
        PositionedDirectional(
          end: _between(iconEnd, NumerSpace.md, open),
          width: _between(_side, fieldWidth, open),
          height: _side,
          child: ListenableBuilder(
            listenable: widget.search.focus,
            builder: (context, child) => _pill(context, open, child!),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (widget.search.isOpen || open > 0)
                  PositionedDirectional(
                    start: _textStart,
                    width: fieldWidth - _textStart - NumerSpace.lg,
                    child: _text(context, open),
                  ),
                PositionedDirectional(start: 0, child: _icon()),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _pill(BuildContext context, double open, Widget child) {
    final scheme = Theme.of(context).colorScheme;
    final rounding = BorderRadius.circular(NumerRadius.field);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow.withValues(alpha: open),
        borderRadius: rounding,
      ),
      position: DecorationPosition.background,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: rounding,
          border: widget.search.focus.hasFocus
              ? Border.all(
                  color: scheme.primary.withValues(alpha: open),
                  width: _focusLine,
                )
              : null,
        ),
        child: ClipRRect(borderRadius: rounding, child: child),
      ),
    );
  }

  Widget _icon() {
    final search = widget.search;
    final isWayBack = widget.closes && search.isOpen;
    return NumerPresence(
      isShown: search.isAvailable,
      child: NumerIconAction(
        icon: AnimatedSwitcher(
          duration: NumerMotion.of(context, NumerMotion.fast),
          child: isWayBack
              ? const BackButtonIcon()
              : const Icon(Icons.search_rounded),
        ),
        tooltip: isWayBack
            ? MaterialLocalizations.of(context).backButtonTooltip
            : search.tooltip,
        onPressed: isWayBack
            ? () => Navigator.of(context).maybePop()
            : search.isOpen
            ? search.focus.requestFocus
            : search.onOpen,
      ),
    );
  }

  Widget _text(BuildContext context, double open) {
    final search = widget.search;
    return IgnorePointer(
      ignoring: !search.isOpen,
      child: FadeTransition(
        opacity: AlwaysStoppedAnimation(
          ((open - _textFrom) / (1 - _textFrom)).clamp(0, 1),
        ),
        child: TextField(
          controller: search.controller,
          focusNode: search.focus,
          maxLength: search.maxLength,
          textInputAction: TextInputAction.search,
          onSubmitted: search.onSubmitted,
          style: context.text.heading.copyWith(fontWeight: FontWeight.w400),
          // the pill around it has the fill and the line
          decoration: InputDecoration(
            isCollapsed: true,
            filled: false,
            counterText: '',
            hintText: search.hint,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
        ),
      ),
    );
  }

  // the title and the other icons make way first and come back last
  Widget _behind(double open) => Positioned.fill(
    child: IgnorePointer(
      ignoring: widget.search.isOpen,
      child: ExcludeSemantics(
        excluding: widget.search.isOpen,
        child: FadeTransition(
          opacity: AlwaysStoppedAnimation((1 - open * 2).clamp(0, 1)),
          child: Row(
            children: [
              Expanded(
                child: Transform.translate(
                  offset: Offset(-_titleShift * open, 0),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: widget.title,
                  ),
                ),
              ),
              const SizedBox(width: _side),
              ...widget.actions,
              SizedBox(width: widget.end),
            ],
          ),
        ),
      ),
    ),
  );

  double _between(double closed, double opened, double open) =>
      closed + (opened - closed) * open;
}
