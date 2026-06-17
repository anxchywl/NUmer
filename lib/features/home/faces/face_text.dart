import 'package:flutter/material.dart';

// app copy, shrinks a little where a translation runs long
class FaceLine extends StatelessWidget {
  const FaceLine(
    this.text,
    this.style, {
    super.key,
    this.alignment = AlignmentDirectional.centerStart,
  });

  final String text;
  final TextStyle style;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: alignment,
    child: Text(text, style: style, maxLines: 1, softWrap: false),
  );
}

// a name somebody typed, any length, so it fades out instead of shrinking
class FaceName extends StatelessWidget {
  const FaceName(
    this.text,
    this.style, {
    super.key,
    this.maxLines = 1,
    this.textAlign,
  });

  final String text;
  final TextStyle style;
  final int maxLines;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: style,
    maxLines: maxLines,
    softWrap: maxLines > 1,
    overflow: TextOverflow.fade,
    textAlign: textAlign,
  );
}

// keeps a block of text at its width and shrinks it whole when it is too tall
class FaceBlock extends StatelessWidget {
  const FaceBlock({
    super.key,
    required this.child,
    this.alignment = AlignmentDirectional.bottomStart,
  });

  final Widget child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Align(
      alignment: alignment,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignment,
        child: SizedBox(width: box.maxWidth, child: child),
      ),
    ),
  );
}
