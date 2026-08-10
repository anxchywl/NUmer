import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/spring_value.dart';

import '../habit_dates.dart';
import '../widgets/habit_text.dart';

const _item = 52.0;
const _pill = 46.0;
const _height = 68.0;
const _side = 15.0;
const _scroll = Duration(milliseconds: 420);

// the days around today, the chosen one stands in the middle
class HabitDayStrip extends StatefulWidget {
  const HabitDayStrip({
    super.key,
    required this.today,
    required this.selected,
    required this.onSelect,
  });

  final DateTime today;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  @override
  State<HabitDayStrip> createState() => _HabitDayStripState();
}

class _HabitDayStripState extends State<HabitDayStrip> {
  ScrollController? _scroller;
  double _width = 0;

  List<DateTime> get _days => datePickerDates(widget.today);
  int get _index => _days.indexOf(widget.selected);

  @override
  void didUpdateWidget(HabitDayStrip old) {
    super.didUpdateWidget(old);
    if (old.selected == widget.selected && old.today == widget.today) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _center());
  }

  @override
  void dispose() {
    _scroller?.dispose();
    super.dispose();
  }

  double _offsetOf(int index) =>
      (_side + index * _item + _item / 2 - _width / 2).clamp(
        0.0,
        double.infinity,
      );

  void _center() {
    final scroller = _scroller;
    if (!mounted || scroller == null || !scroller.hasClients) return;
    final to = _offsetOf(
      _index,
    ).clamp(0.0, scroller.position.maxScrollExtent).toDouble();
    final time = NumerMotion.of(context, _scroll);
    if (time == Duration.zero) return scroller.jumpTo(to);
    scroller.animateTo(to, duration: time, curve: NumerMotion.enter);
  }

  @override
  Widget build(BuildContext context) {
    final height = _height * MediaQuery.textScalerOf(context).scale(10) / 10;
    return SizedBox(
      height: height < _height ? _height : height,
      child: LayoutBuilder(
        builder: (context, box) {
          _width = box.maxWidth;
          final scroller = _scroller ??= ScrollController(
            initialScrollOffset: _offsetOf(_index),
          );
          return SingleChildScrollView(
            controller: scroller,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: _side),
            child: Stack(
              children: [
                _marker(context),
                Row(children: [for (final day in _days) _day(context, day)]),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _marker(BuildContext context) => Positioned.fill(
    child: SpringValue(
      value: _index * _item,
      spring: NumerSpring.release,
      builder: (context, left) => Stack(
        children: [
          Positioned(
            left: left + (_item - _pill) / 2,
            top: 0,
            bottom: 0,
            width: _pill,
            child: _pillOf(Theme.of(context).colorScheme.primary),
          ),
        ],
      ),
    ),
  );

  Widget _pillOf(Color color) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(NumerRadius.lg),
    ),
  );

  Widget _day(BuildContext context, DateTime day) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final isSelected = day == widget.selected;
    final isToday = day == widget.today;
    final name = habitDayName(l10n, day);
    final fast = NumerMotion.of(context, NumerMotion.base);
    final small = isSelected
        ? scheme.onPrimary
        : isToday
        ? scheme.primary
        : scheme.onSurfaceVariant;
    final large = isSelected
        ? scheme.onPrimary
        : isToday
        ? scheme.primary
        : scheme.onSurface;
    return NumerPressable(
      semanticLabel: isToday ? l10n.habitTodayNamed(name) : name,
      selected: isSelected,
      onTap: () {
        if (isSelected) return _center();
        HapticFeedback.selectionClick();
        widget.onSelect(day);
      },
      child: Container(
        width: _pill,
        height: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: (_item - _pill) / 2),
        decoration: BoxDecoration(
          color: isToday && !isSelected
              ? scheme.primary.withValues(alpha: 0.1)
              : null,
          borderRadius: BorderRadius.circular(NumerRadius.lg),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedDefaultTextStyle(
                duration: fast,
                style: context.text.micro.copyWith(color: small),
                child: Text(DateFormat.E(l10n.localeName).format(day)),
              ),
              const SizedBox(height: 3),
              AnimatedDefaultTextStyle(
                duration: fast,
                style: context.text.heading.copyWith(
                  color: large,
                  fontWeight: FontWeight.w700,
                ),
                child: Text('${day.day}'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
