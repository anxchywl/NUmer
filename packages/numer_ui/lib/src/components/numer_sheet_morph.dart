import 'dart:ui' show lerpDouble;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../tokens/numer_motion.dart';

enum SheetSide { content, question }

// as high as the one, the other or something between while one turns into the other
class NumerSheetMorph
    extends SlottedMultiChildRenderObjectWidget<SheetSide, RenderBox> {
  const NumerSheetMorph({
    super.key,
    required this.turn,
    required this.content,
    required this.question,
  });

  final Animation<double> turn;
  final Widget content;
  final Widget? question;

  @override
  Iterable<SheetSide> get slots => SheetSide.values;

  @override
  Widget? childForSlot(SheetSide slot) => switch (slot) {
    SheetSide.content => content,
    SheetSide.question => question,
  };

  @override
  RenderSheetMorph createRenderObject(BuildContext context) =>
      RenderSheetMorph(turn);

  // the turn belongs to the state and stays the same
  @override
  void updateRenderObject(
    BuildContext context,
    RenderSheetMorph renderObject,
  ) {}
}

class RenderSheetMorph extends RenderBox
    with SlottedContainerRenderObjectMixin<SheetSide, RenderBox> {
  RenderSheetMorph(this._turn);

  final Animation<double> _turn;
  final _clip = LayerHandle<ClipRectLayer>();

  RenderBox get _content => childForSlot(SheetSide.content)!;
  RenderBox? get _question => childForSlot(SheetSide.question);

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _turn.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _turn.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }

  Size _between(BoxConstraints limits, Size content, Size? question) {
    if (question == null) return limits.constrain(content);
    final at = NumerMotion.enter.transform(_turn.value);
    return limits.constrain(
      Size(
        limits.hasBoundedWidth ? limits.maxWidth : content.width,
        lerpDouble(content.height, question.height, at)!,
      ),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => _between(
    constraints,
    _content.getDryLayout(constraints),
    _question?.getDryLayout(constraints),
  );

  @override
  void performLayout() {
    _content.layout(constraints, parentUsesSize: true);
    _question?.layout(constraints, parentUsesSize: true);
    size = _between(constraints, _content.size, _question?.size);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final question = _question;
    if (question == null) {
      _clip.layer = null;
      context.paintChild(_content, offset);
      return;
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      (context, offset) {
        context
          ..paintChild(_content, offset)
          ..paintChild(question, offset);
      },
      oldLayer: _clip.layer,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      (_question?.hitTest(result, position: position) ?? false) ||
      _content.hitTest(result, position: position);
}
