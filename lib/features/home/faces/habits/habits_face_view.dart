import 'package:flutter/material.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../../grid/home_widget.dart';
import '../home_face_frame.dart';
import 'habits_face_data.dart';
import 'habits_large.dart';
import 'habits_medium.dart';
import 'habits_small.dart';
import 'habits_texts.dart';

class HabitsFaceView extends StatelessWidget {
  const HabitsFaceView({
    super.key,
    required this.data,
    required this.size,
    this.onOpen,
    this.onToggle,
    this.onAdd,
  });

  final HabitsFaceData data;
  final HomeWidgetSize size;
  final VoidCallback? onOpen;

  // gets the id of the habit
  final ValueChanged<String>? onToggle;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) => HomeFaceFrame(
    size: size,
    onTap: onOpen,
    semanticLabel: size == HomeWidgetSize.small
        ? habitsSemantics(AppLocalizations.of(context)!, data)
        : null,
    child: switch (size) {
      HomeWidgetSize.small => HabitsSmall(data: data, onOpen: onOpen),
      HomeWidgetSize.medium => HabitsMedium(
        data: data,
        onToggle: onToggle,
        onAdd: onAdd,
      ),
      HomeWidgetSize.large => HabitsLarge(
        data: data,
        onOpen: onOpen,
        onToggle: onToggle,
        onAdd: onAdd,
      ),
    },
  );
}
