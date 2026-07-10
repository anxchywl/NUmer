import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';

const _dotSize = 24.0;
const _iconSize = 22.0;
const _disabledAlpha = 0.35;
const _maxTextScale = 1.3;

class CoursePageHeader extends StatelessWidget implements PreferredSizeWidget {
  const CoursePageHeader({
    super.key,
    required this.course,
    required this.isRunning,
    required this.onDelete,
  });

  final Course course;

  // a course that is being studied is not changed under its session
  final bool isRunning;
  final VoidCallback onDelete;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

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
    return AppBar(
      titleSpacing: 0,
      title: MediaQuery.withClampedTextScaling(
        maxScaleFactor: _maxTextScale,
        child: Row(
          children: [
            Container(
              width: _dotSize,
              height: _dotSize,
              decoration: BoxDecoration(
                color: course.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                course.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.itemStrong,
              ),
            ),
          ],
        ),
      ),
      actions: [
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
        const SizedBox(width: NumerSpace.xs),
      ],
    );
  }

  Widget _action({
    required String tooltip,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) => NumerIconAction(
    tooltip: tooltip,
    onPressed: isRunning ? null : onPressed,
    icon: Icon(
      icon,
      size: _iconSize,
      color: isRunning ? color.withValues(alpha: _disabledAlpha) : color,
    ),
  );
}
