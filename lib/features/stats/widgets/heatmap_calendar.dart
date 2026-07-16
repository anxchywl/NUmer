import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:numer_app/features/stats/data/heatmap_service.dart';

class HeatmapCalendar extends StatefulWidget {
  final DateTime focusedDay;
  final DateTime? selectedDay;
  final bool startsOnSunday;
  final Function(DateTime, DateTime) onDaySelected;

  const HeatmapCalendar({
    super.key,
    required this.focusedDay,
    required this.selectedDay,
    required this.startsOnSunday,
    required this.onDaySelected,
  });

  @override
  State<HeatmapCalendar> createState() => _HeatmapCalendarState();
}

class _HeatmapCalendarState extends State<HeatmapCalendar> {
  late final HeatmapService _service;
  Map<DateTime, int> _dailyMinutes = {};
  late DateTime _currentFocusedDay;

  static const List<Color> _greens = [
    Colors.transparent,
    Color(0xFFD6F5D6),
    Color(0xFFB3E6B3),
    Color(0xFF80D180),
    Color(0xFF4DB84D),
    Color(0xFF269926),
    Color(0xFF196127),
  ];

  @override
  void initState() {
    super.initState();
    _service = HeatmapService();
    _currentFocusedDay = widget.focusedDay;
    _service.addListener(_onServiceUpdate);
    _fetchMonth(_currentFocusedDay);
  }

  @override
  void dispose() {
    _service.removeListener(_onServiceUpdate);
    super.dispose();
  }

  void _onServiceUpdate() {
    if (mounted) {
      _fetchMonth(_currentFocusedDay);
    }
  }

  Future<void> _fetchMonth(DateTime date) async {
    // Only fetch for the currently focused month.
    // The service handles caching.
    final data = await _service.fetchMonth(date);
    if (!mounted) return;
    setState(() {
      _dailyMinutes = data;
    });
  }

  int _getLevel(int minutes) {
    if (minutes <= 0) return 0;
    if (minutes < 30) return 1;
    if (minutes < 60) return 2;
    if (minutes < 90) return 3;
    if (minutes < 120) return 4;
    if (minutes < 150) return 5;
    return 6;
  }

  Color _getColor(int minutes) {
    final level = _getLevel(minutes);
    return _greens[level];
  }

  @override
  Widget build(BuildContext context) {
    return TableCalendar(
      firstDay: DateTime(2025, 1, 1),
      lastDay: DateTime.now().add(const Duration(days: 365)),
      focusedDay: _currentFocusedDay,
      locale: Localizations.localeOf(context).languageCode,
      selectedDayPredicate: (day) => isSameDay(widget.selectedDay, day),
      onDaySelected: widget.onDaySelected,
      onPageChanged: (focusedDay) {
        _currentFocusedDay = focusedDay;
        _fetchMonth(focusedDay);
      },
      calendarFormat: CalendarFormat.month,
      startingDayOfWeek: widget.startsOnSunday
          ? StartingDayOfWeek.sunday
          : StartingDayOfWeek.monday,
      daysOfWeekHeight: MediaQuery.textScalerOf(context).scale(20),
      headerStyle: const HeaderStyle(
        formatButtonVisible: false,
        titleCentered: true,
        // the arrows stand on the edges of the page
        leftChevronMargin: EdgeInsets.zero,
        leftChevronPadding: EdgeInsets.fromLTRB(0, 12, 20, 12),
        rightChevronMargin: EdgeInsets.zero,
        rightChevronPadding: EdgeInsets.fromLTRB(20, 12, 0, 12),
      ),
      calendarBuilders: CalendarBuilders(
        defaultBuilder: (context, day, focusedDay) {
          return _buildCell(day, isToday: false);
        },
        todayBuilder: (context, day, focusedDay) {
          return _buildCell(day, isToday: true);
        },
        selectedBuilder: (context, day, focusedDay) {
          return _buildCell(
            day,
            isToday: isSameDay(day, DateTime.now()),
            isSelected: true,
          );
        },
        outsideBuilder: (context, day, focusedDay) {
          return null;
        },
      ),
    );
  }

  Widget _buildCell(
    DateTime day, {
    bool isToday = false,
    bool isSelected = false,
  }) {
    final key = DateTime(day.year, day.month, day.day);
    final minutes = _dailyMinutes[key] ?? 0;
    final color = _getColor(minutes);
    final hasHeat = minutes > 0;

    BoxDecoration? decoration;
    TextStyle? textStyle;

    textStyle = Theme.of(context).textTheme.bodyMedium;

    if (isSelected) {
      decoration = BoxDecoration(
        color: Theme.of(context).primaryColor,
        shape: BoxShape.circle,
      );
      textStyle = textStyle?.copyWith(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      );
    } else if (hasHeat) {
      decoration = BoxDecoration(color: color, shape: BoxShape.circle);
      textStyle = textStyle?.copyWith(
        color: _getLevel(minutes) > 4 ? Colors.white : Colors.black87,
        fontWeight: FontWeight.w600,
      );
    } else if (isToday) {
      decoration = BoxDecoration(
        border: Border.all(color: Theme.of(context).primaryColor),
        shape: BoxShape.circle,
      );
      textStyle = textStyle?.copyWith(
        color: Theme.of(context).primaryColor,
        fontWeight: FontWeight.bold,
      );
    }

    return Center(
      child: Container(
        margin: const EdgeInsets.all(6.0),
        alignment: Alignment.center,
        decoration: decoration,
        child: Text('${day.day}', style: textStyle),
      ),
    );
  }
}
