import 'package:flutter/rendering.dart';

import 'monster_motion.dart';
import 'monster_scene.dart';
import 'svg_path.dart';

const monsterField = 200.0;
const _halfCapital = .36;

// draws a scene at a moment, the letters come from the theme
class MonsterDrawing {
  MonsterDrawing(this.scene, this.letters);

  final MonsterScene scene;
  final TextStyle letters;
  final _texts = <SceneText, TextPainter>{};

  // in a field of 200, `seconds` stays at 0 for a still picture
  void paint(Canvas canvas, double seconds) =>
      _group(canvas, scene.root, seconds, 1);

  void dispose() {
    for (final text in _texts.values) {
      text.dispose();
    }
  }

  void _group(Canvas canvas, SceneGroup group, double seconds, double opacity) {
    final own = group.fades?.at(seconds).first ?? group.opacity;
    final pose = group.habit?.poses.at(seconds);
    final isFading = group.habit?.isFading ?? false;
    final shown = opacity * own * (isFading ? pose![5] : 1);
    if (shown <= 0) return;
    final matrix = _matrix(group, pose, seconds);
    final saves = matrix != null || group.isCutToBody;
    if (saves) canvas.save();
    if (matrix != null) canvas.transform(matrix.storage);
    if (group.isCutToBody) canvas.clipPath(scene.body);
    for (final child in group.children) {
      switch (child) {
        case SceneGroup():
          _group(canvas, child, seconds, shown);
        case SceneShape():
          _shape(canvas, child, seconds, shown);
        case SceneText():
          _text(canvas, child);
      }
    }
    if (saves) canvas.restore();
  }

  Matrix4? _matrix(SceneGroup group, List<double>? pose, double seconds) {
    final moves = group.moves;
    if (moves != null) {
      final (kind, numbers) = moves;
      final matrix = Matrix4.identity();
      applyTransform(matrix, kind, numbers.at(seconds));
      return matrix;
    }
    if (pose == null) return group.transform;
    final [x, y, turn, width, height, _] = pose;
    final origin = group.origin ?? Offset.zero;
    final matrix = Matrix4.identity()
      ..translateByDouble(origin.dx + x, origin.dy + y, 0, 1);
    applyTransform(matrix, TransformKind.rotate, [turn]);
    applyTransform(matrix, TransformKind.scale, [width, height]);
    return matrix..translateByDouble(-origin.dx, -origin.dy, 0, 1);
  }

  void _shape(Canvas canvas, SceneShape shape, double seconds, double opacity) {
    final shown = opacity * (shape.fades?.at(seconds).first ?? shape.opacity);
    if (shown <= 0) return;
    final transform = shape.transform;
    if (transform != null) {
      canvas
        ..save()
        ..transform(transform.storage);
    }
    final path = _path(shape, seconds);
    for (final paint in [?shape.fill, ?shape.stroke]) {
      canvas.drawPath(path, shown < 1 ? _faded(paint, shown) : paint);
    }
    if (transform != null) canvas.restore();
  }

  Path _path(SceneShape shape, double seconds) {
    final (:bends, :slides, :dash) = (
      bends: shape.bends,
      slides: shape.slides,
      dash: shape.dash,
    );
    if (bends == null && slides == null) return shape.still;
    final path = bends?.at(seconds).build() ?? shape.outline;
    if (dash == null) return path;
    return dashed(
      path,
      dash.pattern,
      offset: slides?.at(seconds).first ?? 0,
      totalLength: dash.totalLength,
    );
  }

  Paint _faded(Paint paint, double opacity) =>
      Paint.from(paint)
        ..color = paint.color.withValues(alpha: paint.color.a * opacity);

  void _text(Canvas canvas, SceneText node) {
    final text = _texts[node] ??= fitWords(node, letters);
    final baseline = text.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    final size = text.text!.style!.fontSize!;
    final down = node.room == null ? 0 : size * _halfCapital;
    text.paint(canvas, node.at + Offset(-text.width / 2, down - baseline));
  }
}

// the words of a sign, small enough for the board they are on
TextPainter fitWords(SceneText node, TextStyle letters) {
  TextPainter layout(double size) => TextPainter(
    text: TextSpan(
      text: node.text,
      style: letters.apply(fontSizeFactor: size).copyWith(color: node.color),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final text = layout(node.size);
  final room = node.room;
  if (room == null || text.width <= room) return text;
  final factor = room / text.width;
  text.dispose();
  return layout(node.size * factor);
}
