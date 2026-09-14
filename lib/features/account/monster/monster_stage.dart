import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:numer_ui/numer_ui.dart';

import '../widgets/universal_avatar.dart';
import 'monster_avatar.dart';
import 'monster_index.dart';
import 'monster_palette.dart';
import 'monster_swap.dart';
import 'monster_traits.dart';

// how tall a figure is for its width, some of it stands below the circle
const _figureHeight = 1.2;
const _stage = 1250;
const _backdropFrom = 340;

// a large avatar, the next one takes its place in one of five ways
class MonsterStage extends StatefulWidget {
  const MonsterStage({
    super.key,
    required this.index,
    required this.size,
    this.name,
    this.colorValue,
  });

  final int? index;
  final double size;

  // for a picture or initials chosen before there were characters
  final String? name;
  final int? colorValue;

  @override
  State<MonsterStage> createState() => _MonsterStageState();
}

class _MonsterStageState extends State<MonsterStage>
    with SingleTickerProviderStateMixin {
  late final _swap = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _stage),
    value: 1,
  );
  final _random = math.Random();
  int? _old;

  // the first swap is always the landing
  int _way = 0;
  bool _hasSwapped = false;
  bool _mayMove = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _mayMove = avatarsMove(context);
  }

  @override
  void didUpdateWidget(MonsterStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;
    _old = oldWidget.index;
    if (!_mayMove) {
      _swap.value = 1;
      return;
    }
    if (_hasSwapped) {
      _way =
          (_way + 1 + _random.nextInt(swapWays.length - 1)) % swapWays.length;
    }
    _hasSwapped = true;
    _swap.forward(from: 0);
  }

  @override
  void dispose() {
    _swap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // built once a swap, the frames only move them
    final next = _figure(widget.index);
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _swap,
        builder: (context, _) =>
            _frame(next, _swap.isAnimating ? _figure(_old) : null),
      ),
    );
  }

  Widget _frame(Widget next, Widget? old) {
    final way = swapWays[_way];
    final passed = _swap.value * _stage;
    final t = math.min(1.0, passed / way.milliseconds);
    final tint = ((passed - _backdropFrom) / NumerMotion.slow.inMilliseconds)
        .clamp(0.0, 1.0);
    // keyed, so the new one keeps moving once the old one is gone
    final figures = [
      if (old != null && t < way.leaves.last.at)
        _posed(old, _old, SwapPose.along(way.leaves, t)),
      _posed(next, widget.index, SwapPose.along(way.comes, t)),
    ];
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color.lerp(
              _backdrop(_old),
              _backdrop(widget.index),
              Curves.ease.transform(tint),
            ),
          ),
        ),
        // a swap happens inside the circle
        ClipOval(
          child: Stack(
            clipBehavior: Clip.none,
            fit: StackFit.expand,
            children: way.isOldInFront ? figures.reversed.toList() : figures,
          ),
        ),
      ],
    );
  }

  Widget _posed(Widget figure, int? index, SwapPose pose) {
    final size = widget.size;
    return Visibility.maintain(
      key: ValueKey(index),
      visible: pose.opacity > 0,
      child: Transform(
        alignment: Alignment.bottomCenter,
        transform: Matrix4.identity()
          ..translateByDouble(
            pose.x * size,
            pose.y * size * _figureHeight,
            0,
            1,
          )
          ..rotateZ(pose.turn * math.pi / 180)
          ..scaleByDouble(pose.width, pose.height, 1, 1),
        child: figure,
      ),
    );
  }

  Widget _figure(int? index) {
    final number = monsterNumberOf(index);
    return number == null
        ? UniversalAvatar(
            name: widget.name,
            avatarIndex: index,
            avatarColorValue: widget.colorValue,
            size: widget.size,
          )
        : MonsterView(
            number: number,
            size: widget.size,
            isLive: true,
            isRound: false,
          );
  }

  Color? _backdrop(int? index) {
    final number = monsterNumberOf(index);
    if (number == null) return null;
    final traits = MonsterTraits(number);
    return MonsterPalette.of(traits).backdropOf(traits);
  }
}
