import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import '../data/avatar_motion.dart';
import 'monster_traits.dart';
import 'scene/monster_painter.dart';
import 'scene/monster_scene.dart';
import 'scene/scene_reader.dart';

const _kept = 48;
const _frame = Duration(milliseconds: 33);

// still ones are read once, lists show the same few again and again
final _stills = <int, MonsterScene>{};

MonsterScene _still(int number) {
  final scene =
      _stills.remove(number) ??
      readMonster(MonsterTraits(number), isLive: false);
  _stills[number] = scene;
  if (_stills.length > _kept) _stills.remove(_stills.keys.first);
  return scene;
}

// off in the settings of the app or of the phone
bool avatarsMove(BuildContext context) =>
    !MediaQuery.disableAnimationsOf(context) &&
    (context.watch<AvatarMotion?>()?.isOn ?? true);

// the character of a number, moving only when it is asked to
class MonsterView extends StatefulWidget {
  const MonsterView({
    super.key,
    required this.number,
    required this.size,
    this.isLive = false,
    this.isRound = true,
  });

  final int number;
  final double size;
  final bool isLive;

  // without the circle it can stand on a stage of its own
  final bool isRound;

  @override
  State<MonsterView> createState() => _MonsterViewState();
}

class _MonsterViewState extends State<MonsterView>
    with SingleTickerProviderStateMixin {
  final _seconds = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker(_tick);
  MonsterDrawing? _drawing;
  Duration _drawnAt = Duration.zero;
  bool _mayMove = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _mayMove = avatarsMove(context);
    _draw();
  }

  @override
  void didUpdateWidget(MonsterView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.number != widget.number ||
        oldWidget.isLive != widget.isLive) {
      _draw();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _drawing?.dispose();
    _seconds.dispose();
    super.dispose();
  }

  void _draw() {
    final moves = widget.isLive && _mayMove;
    final number = widget.number;
    _drawing?.dispose();
    _drawing = MonsterDrawing(
      moves ? readMonster(MonsterTraits(number), isLive: true) : _still(number),
      context.text.initials(1),
    );
    _ticker.stop();
    _seconds.value = 0;
    _drawnAt = Duration.zero;
    if (moves) _ticker.start();
  }

  // half the frames are enough for a drawn character
  void _tick(Duration elapsed) {
    if (elapsed - _drawnAt < _frame) return;
    _drawnAt = elapsed;
    _seconds.value = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.square(widget.size),
      painter: _MonsterPainter(_drawing!, _seconds, isRound: widget.isRound),
    ),
  );
}

class _MonsterPainter extends CustomPainter {
  _MonsterPainter(this.drawing, this.seconds, {required this.isRound})
    : super(repaint: seconds);

  final MonsterDrawing drawing;
  final ValueNotifier<double> seconds;
  final bool isRound;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (isRound) {
      canvas
        ..clipPath(Path()..addOval(Offset.zero & size))
        ..drawRect(Offset.zero & size, Paint()..color = drawing.scene.backdrop);
    }
    canvas.scale(size.width / monsterField);
    drawing.paint(canvas, seconds.value);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MonsterPainter oldDelegate) =>
      oldDelegate.drawing != drawing || oldDelegate.isRound != isRound;
}
