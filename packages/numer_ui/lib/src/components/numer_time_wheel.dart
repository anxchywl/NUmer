import 'package:flutter/material.dart';
import '../feedback/numer_feedback.dart';
import '../tokens/numer_text.dart';
import '../tokens/numer_tile_text.dart';

const _row = 44.0;
const _rows = 3;
const _width = 76.0;

// a time of day on two wheels, in minutes since midnight
class NumerTimeWheel extends StatefulWidget {
  const NumerTimeWheel({
    super.key,
    required this.minutes,
    required this.onChanged,
    required this.hoursLabel,
    required this.minutesLabel,
  });

  final int minutes;
  final ValueChanged<int> onChanged;
  final String hoursLabel;
  final String minutesLabel;

  @override
  State<NumerTimeWheel> createState() => _NumerTimeWheelState();
}

class _NumerTimeWheelState extends State<NumerTimeWheel> {
  late int _hour = widget.minutes ~/ 60;
  late int _minute = widget.minutes % 60;
  late final _hours = FixedExtentScrollController(initialItem: _hour);
  late final _minutes = FixedExtentScrollController(initialItem: _minute);

  @override
  void dispose() {
    _hours.dispose();
    _minutes.dispose();
    super.dispose();
  }

  void _turned({int? hour, int? minute}) {
    NumerFeedback.play(NumerTouch.pick);
    setState(() {
      _hour = hour ?? _hour;
      _minute = minute ?? _minute;
    });
    widget.onChanged(_hour * 60 + _minute);
  }

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.3,
    child: SizedBox(
      height: _row * _rows,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _wheel(
            _hours,
            count: 24,
            shown: _hour,
            label: widget.hoursLabel,
            onTurned: (hour) => _turned(hour: hour),
          ),
          ExcludeSemantics(child: Text(':', style: context.text.figure)),
          _wheel(
            _minutes,
            count: 60,
            shown: _minute,
            label: widget.minutesLabel,
            onTurned: (minute) => _turned(minute: minute),
          ),
        ],
      ),
    ),
  );

  Widget _wheel(
    FixedExtentScrollController controller, {
    required int count,
    required int shown,
    required String label,
    required ValueChanged<int> onTurned,
  }) {
    final scheme = Theme.of(context).colorScheme;
    void step(int by) => controller.jumpToItem(controller.selectedItem + by);
    return Semantics(
      container: true,
      label: label,
      value: '$shown',
      increasedValue: '${(shown + 1) % count}',
      decreasedValue: '${(shown - 1) % count}',
      onIncrease: () => step(1),
      onDecrease: () => step(-1),
      excludeSemantics: true,
      child: SizedBox(
        width: _width,
        child: ListWheelScrollView.useDelegate(
          controller: controller,
          itemExtent: _row,
          diameterRatio: 1.6,
          physics: const FixedExtentScrollPhysics(),
          onSelectedItemChanged: (index) => onTurned(index % count),
          childDelegate: ListWheelChildLoopingListDelegate(
            children: [
              for (var value = 0; value < count; value++)
                Center(
                  child: Text(
                    '$value'.padLeft(2, '0'),
                    style: context.text.figure.copyWith(
                      color: value == shown
                          ? scheme.primary
                          : scheme.onSurfaceVariant.withValues(alpha: 0.5),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
