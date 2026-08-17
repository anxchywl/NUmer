import 'package:flutter/material.dart';

import 'package:numer_app/shared/widgets/mode_switch.dart';

class SettingsSegments<T> extends StatelessWidget {
  const SettingsSegments({
    super.key,
    required this.segments,
    required this.selected,
    required this.onSelected,
  });

  final List<(T, String)> segments;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => ModeSwitch(
    labels: [for (final (_, label) in segments) label],
    selected: segments.indexWhere((segment) => segment.$1 == selected),
    onSelect: (index) {
      final (value, _) = segments[index];
      if (value != selected) onSelected(value);
    },
  );
}
