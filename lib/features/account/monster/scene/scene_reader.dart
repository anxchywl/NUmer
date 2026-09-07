import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

import '../monster_markup_builder.dart';
import '../monster_palette.dart';
import '../monster_traits.dart';
import 'monster_motion.dart';
import 'monster_scene.dart';
import 'svg_path.dart';

final _tag = RegExp(r'<(/?)(\w+)([^>]*?)(/?)>([^<]*)');
final _attribute = RegExp(r'([\w-]+)="([^"]*)"');
final _function = RegExp(r'(\w+)\(([^)]*)\)');
final _number = RegExp(r'-?(?:\d+\.?\d*|\.\d+)');

typedef _Attributes = Map<String, String>;

MonsterScene readMonster(MonsterTraits traits, {required bool isLive}) {
  final (:figure, :body) = buildMonster(traits, isLive: isLive);
  final palette = MonsterPalette.of(traits);
  final habits = isLive
      ? monsterHabits(traits.between)
      : const <String, Habit>{};
  return MonsterScene(
    root: _SceneReader(palette, habits).read(figure),
    body: SvgPath.parse(body).build(),
    backdrop: palette.backdropOf(traits),
  );
}

// reads the few parts of svg the markup of the monsters is written in
class _SceneReader {
  _SceneReader(this._palette, this._habits);

  final MonsterPalette _palette;
  final Map<String, Habit> _habits;

  SceneGroup read(String markup) {
    final root = SceneGroup();
    final open = <SceneNode>[root];
    for (final match in _tag.allMatches(markup)) {
      final name = match[2]!;
      if (match[1]!.isNotEmpty) {
        if (name != 'text') open.removeLast();
        continue;
      }
      final values = {
        for (final m in _attribute.allMatches(match[3]!)) m[1]!: m[2]!,
      };
      if (name.startsWith('animate')) {
        _animate(open.last, values);
        continue;
      }
      final node = switch (name) {
        'g' => _group(values),
        'text' => _text(values, match[5]!),
        _ => _shape(name, values),
      };
      (open.last as SceneGroup).children.add(node);
      if (match[4]!.isEmpty && name != 'text') open.add(node);
    }
    return root;
  }

  SceneGroup _group(_Attributes values) => SceneGroup(
    transform: _transform(values['transform']),
    habit: _habits[values['class']],
    origin: switch (_numbers(values['style'] ?? '')) {
      [final x, final y] => Offset(x, y),
      _ => values['class'] == 'f' ? const Offset(100, 200) : null,
    },
    opacity: double.parse(values['opacity'] ?? '1'),
  )..isCutToBody = values.containsKey('clip-path');

  SceneText _text(_Attributes values, String text) => SceneText(
    text: text,
    at: Offset(double.parse(values['x']!), double.parse(values['y']!)),
    size: double.parse(values['font-size']!),
    color: _palette.read(values['fill']!),
    room: double.tryParse(values['textLength'] ?? ''),
  );

  SceneShape _shape(String name, _Attributes values) {
    double at(String key) => double.parse(values[key] ?? '0');
    final outline = switch (name) {
      'path' => SvgPath.parse(values['d']!).build(),
      'circle' =>
        Path()..addOval(
          Rect.fromCircle(center: Offset(at('cx'), at('cy')), radius: at('r')),
        ),
      'ellipse' =>
        Path()..addOval(
          Rect.fromCenter(
            center: Offset(at('cx'), at('cy')),
            width: at('rx') * 2,
            height: at('ry') * 2,
          ),
        ),
      _ => _rect(at),
    };
    final dash = values['stroke-dasharray'];
    final length = values['pathLength'];
    return SceneShape(
      outline: outline,
      fill: _paint(values, 'fill'),
      stroke: _paint(values, 'stroke'),
      transform: _transform(values['transform']),
      dash: dash == null
          ? null
          : (
              pattern: _numbers(dash),
              totalLength: length == null ? null : double.parse(length),
            ),
      opacity: double.parse(values['opacity'] ?? '1'),
    );
  }

  // a corner cannot be larger than half a side
  Path _rect(double Function(String key) at) {
    final (width, height) = (at('width'), at('height'));
    return Path()..addRRect(
      RRect.fromRectXY(
        Rect.fromLTWH(at('x'), at('y'), width, height),
        at('rx').clamp(0, width / 2),
        at('rx').clamp(0, height / 2),
      ),
    );
  }

  Paint? _paint(_Attributes values, String kind) {
    final color = values[kind];
    if (color == null || color == 'none') return null;
    final opacity = double.parse(values['$kind-opacity'] ?? '1');
    final own = _palette.read(color);
    final paint = Paint()..color = own.withValues(alpha: own.a * opacity);
    if (kind == 'fill') return paint;
    return paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = double.parse(values['stroke-width'] ?? '1')
      ..strokeCap = values['stroke-linecap'] == 'round'
          ? StrokeCap.round
          : StrokeCap.butt
      ..strokeJoin = values['stroke-linejoin'] == 'round'
          ? StrokeJoin.round
          : StrokeJoin.miter;
  }

  void _animate(SceneNode node, _Attributes values) {
    final steps = values['values']!.split(';');
    final timeline = _timeline(values, steps.length);
    final target = values['attributeName'];
    if (target == 'd') {
      final paths = [for (final step in steps) SvgPath.parse(step)];
      (node as SceneShape).bends = Shapes(timeline, paths);
      return;
    }
    final numbers = Numbers(timeline, [
      for (final step in steps) _numbers(step),
    ]);
    switch ((target, node)) {
      case ('transform', final SceneGroup node):
        node.moves = (TransformKind.values.byName(values['type']!), numbers);
      case ('opacity', final SceneGroup node):
        node.fades = numbers;
      case ('opacity', final SceneShape node):
        node.fades = numbers;
      case ('stroke-dashoffset', final SceneShape node):
        node.slides = numbers;
      default:
        throw FormatException('unknown animation', target);
    }
  }

  Timeline _timeline(_Attributes values, int count) {
    final times = values['keyTimes'];
    final ease = values['keySplines']?.split(';').first;
    return Timeline(
      times: times == null
          ? [for (var i = 0; i < count; i++) i / (count - 1)]
          : _numbers(times),
      period: _numbers(values['dur']!).single,
      phase: -(_numbers(values['begin'] ?? '0').single),
      curve: switch (_numbers(ease ?? '')) {
        [final a, final b, final c, final d] => Cubic(a, b, c, d),
        _ => Curves.linear,
      },
      isStepped: values['calcMode'] == 'discrete',
    );
  }

  Matrix4? _transform(String? value) {
    if (value == null) return null;
    final matrix = Matrix4.identity();
    for (final m in _function.allMatches(value)) {
      applyTransform(
        matrix,
        TransformKind.values.byName(m[1]!),
        _numbers(m[2]!),
      );
    }
    return matrix;
  }

  static List<double> _numbers(String value) => [
    for (final m in _number.allMatches(value)) double.parse(m[0]!),
  ];
}
