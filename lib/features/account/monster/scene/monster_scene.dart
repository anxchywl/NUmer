import 'package:flutter/rendering.dart';

import 'monster_motion.dart';
import 'svg_path.dart';

typedef Dash = ({List<double> pattern, double? totalLength});

sealed class SceneNode {
  const SceneNode();
}

class SceneGroup extends SceneNode {
  SceneGroup({this.transform, this.habit, this.origin, this.opacity = 1});

  final Matrix4? transform;
  final Habit? habit;
  final Offset? origin;
  final double opacity;
  bool isCutToBody = false;

  // these take the place of the still values
  (TransformKind, Numbers)? moves;
  Numbers? fades;
  final children = <SceneNode>[];
}

class SceneShape extends SceneNode {
  SceneShape({
    required this.outline,
    this.fill,
    this.stroke,
    this.transform,
    this.dash,
    this.opacity = 1,
  }) : still = dash == null
           ? outline
           : dashed(outline, dash.pattern, totalLength: dash.totalLength);

  final Path outline;
  final Path still;
  final Paint? fill;
  final Paint? stroke;
  final Matrix4? transform;
  final Dash? dash;
  final double opacity;

  Shapes? bends;
  Numbers? slides;
  Numbers? fades;
}

class SceneText extends SceneNode {
  const SceneText({
    required this.text,
    required this.at,
    required this.size,
    required this.color,
    this.room,
  });

  final String text;
  final Offset at;
  final double size;
  final Color color;

  // how wide it may get, `at` is its middle then
  final double? room;
}

class MonsterScene {
  const MonsterScene({
    required this.root,
    required this.body,
    required this.backdrop,
  });

  final SceneGroup root;
  final Path body;
  final Color backdrop;
}
