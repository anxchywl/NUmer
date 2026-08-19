import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';

const _iconSize = 20.0;
const _disabledAlpha = 0.38;

class CourseSheetHeader extends StatelessWidget {
  const CourseSheetHeader({
    super.key,
    required this.course,
    required this.isRunning,
    required this.onDelete,
  });

  final Course course;

  // a course that is being studied is not changed under its session
  final bool isRunning;
  final VoidCallback onDelete;

  Future<void> _toggleHidden(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final isHidden = !course.hiddenFromLeaderboard;
    await context.read<AppState>().updateCourse(
      course.copyWith(hiddenFromLeaderboard: isHidden),
    );
    if (!context.mounted) return;
    showAppMessage(
      context,
      isHidden
          ? l10n.courseHiddenFromLeaderboard
          : l10n.courseVisibleInLeaderboard,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              course.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.text.heading,
            ),
          ),
        ),
        _action(
          tooltip: course.hiddenFromLeaderboard
              ? l10n.unhideFromLeaderboard
              : l10n.hideFromLeaderboard,
          icon: course.hiddenFromLeaderboard
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          color: colors.onSurfaceVariant,
          onPressed: () => _toggleHidden(context),
        ),
        _action(
          tooltip: l10n.editCourse,
          icon: Icons.edit_outlined,
          color: colors.onSurfaceVariant,
          onPressed: () => showEditCourseDialog(context, course),
        ),
        _action(
          tooltip: l10n.delete,
          icon: Icons.delete_outline,
          color: colors.error,
          onPressed: onDelete,
        ),
      ],
    );
  }

  Widget _action({
    required String tooltip,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) => Transform.translate(
    // the last icon ends where the rest of the sheet does
    offset: const Offset((48 - _iconSize) / 2, 0),
    child: NumerIconAction(
      tooltip: tooltip,
      onPressed: isRunning ? null : onPressed,
      icon: Icon(
        icon,
        size: _iconSize,
        color: isRunning ? color.withValues(alpha: _disabledAlpha) : color,
      ),
    ),
  );
}
