import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../weeks/week_builder.dart';
import '../data/class_timetable.dart';
import '../data/course_rules.dart';
import 'class_colors.dart';
import 'course_facts.dart';

Future<void> showCoursesSheet(
  BuildContext context, {
  required WeekBuilder builder,
  required CourseRulebook rules,
}) => showNumerFormSheet<void>(
  context,
  builder: (_) => CoursesSheet(builder: builder, rules: rules),
);

// finds courses of the term and puts them into the week
class CoursesSheet extends StatefulWidget {
  const CoursesSheet({super.key, required this.builder, required this.rules});

  final WeekBuilder builder;
  final CourseRulebook rules;

  @override
  State<CoursesSheet> createState() => _CoursesSheetState();
}

class _CoursesSheetState extends State<CoursesSheet> {
  final _field = TextEditingController();
  final _scroll = ScrollController();
  final _focus = NumerSheetFocusMode();
  ClassCourse? _open;

  @override
  void dispose() {
    _scroll.dispose();
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _show(ClassCourse? course) {
    _focus.release();
    setState(() => _open = course);
  }

  void _add(ClassCourse course) {
    NumerFeedback.play(NumerTouch.done);
    widget.builder.add(course);
    _field.clear();
    _show(null);
  }

  void _remove(ClassCourse course) {
    widget.builder.remove(course.code);
    _show(null);
  }

  @override
  Widget build(BuildContext context) {
    final open = _open;
    return NumerSheetStepsScope(
      onBack: open == null ? null : () => _show(null),
      child: NumerStepMorph(
        child: open == null
            ? _list(context)
            : NumerSheetFrame(
                key: ValueKey(open.code),
                child: _course(context, open),
              ),
      ),
    );
  }

  Widget _list(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    _focus.setKeyboardVisible(keyboard > 0);
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            NumerSpace.lg,
            0,
            NumerSpace.lg,
            NumerSpace.lg,
          ),
          child: ListenableBuilder(
            listenable: _focus,
            builder: (context, _) => NumerSheetScroll.slivers(
              controller: _scroll,
              slivers: [
                SliverToBoxAdapter(child: _search(context, l10n)),
                ListenableBuilder(
                  listenable: Listenable.merge([_field, widget.builder]),
                  builder: (context, _) => _found(context, l10n),
                ),
                SliverToBoxAdapter(
                  child: NumerFocusActions(
                    isTyping: _focus.isTyping,
                    doneLabel: l10n.focusDone,
                    onDone: _focus.release,
                    actions: const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _search(BuildContext context, AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NumerFocusFold(
        hidden: _focus.hidesChrome,
        animateSize: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: NumerSpace.md),
          child: NumerSheetBar(title: l10n.courseList, hasBack: false),
        ),
      ),
      TextField(
        controller: _field,
        focusNode: _focus.nodeFor('search'),
        autocorrect: false,
        style: context.text.heading.copyWith(fontWeight: FontWeight.w400),
        textInputAction: TextInputAction.search,
        onEditingComplete: _focus.release,
        onChanged: (_) => _scroll.jumpTo(0),
        decoration: numerFieldDecoration(
          context,
          hint: l10n.courseSearch,
          icon: Icons.search,
          isOnSheet: true,
        ),
      ),
      const SizedBox(height: NumerSpace.sm),
    ],
  );

  Widget _found(BuildContext context, AppLocalizations l10n) {
    final hasQuery = _field.text.trim().isNotEmpty;
    final chosen = widget.builder.courses;
    final courses = hasQuery
        ? widget.builder.term.search(_field.text)
        : [for (final built in chosen) built.course];
    if (courses.isEmpty && hasQuery) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: NumerSpace.xxl),
          child: Text(
            l10n.courseSearchNothing,
            textAlign: TextAlign.center,
            style: context.text.heading,
          ),
        ),
      );
    }
    final gone = hasQuery ? const <String>[] : widget.builder.gone;
    final colors = {for (final built in chosen) built.course.code: built.color};
    return SliverList.builder(
      itemCount: courses.length + gone.length,
      itemBuilder: (context, index) {
        if (index >= courses.length) {
          final code = gone[index - courses.length];
          return _GoneRow(
            key: ValueKey(code),
            code: code,
            onRemove: () => widget.builder.remove(code),
          );
        }
        final course = courses[index];
        return _CourseRow(
          key: ValueKey(course.code),
          course: course,
          color: colors[course.code],
          onTap: () => _show(course),
        );
      },
    );
  }

  Widget _course(BuildContext context, ClassCourse course) {
    final l10n = AppLocalizations.of(context)!;
    final isAdded = widget.builder.has(course.code);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NumerSheetBar(
          title: course.code,
          onBack: () => _show(null),
          actions: [
            if (isAdded)
              NumerSheetBarAction(
                icon: Icons.delete_outline,
                tooltip: l10n.courseRemove,
                isDestructive: true,
                onPressed: () => _remove(course),
              )
            else
              NumerSheetBarAction(
                icon: Icons.check_rounded,
                tooltip: l10n.add,
                onPressed: () => _add(course),
              ),
          ],
        ),
        Text(
          course.title,
          textAlign: TextAlign.center,
          style: context.text.label,
        ),
        const SizedBox(height: NumerSpace.lg),
        CourseFacts(
          course: course,
          rules: widget.rules.of(widget.builder.term.id, course.code),
        ),
      ],
    );
  }
}

class _GoneRow extends StatelessWidget {
  const _GoneRow({super.key, required this.code, required this.onRemove});

  final String code;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NumerSpace.xs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(code, style: context.text.heading),
                Text(l10n.courseGone, style: context.text.label),
              ],
            ),
          ),
          NumerSheetBarAction(
            icon: Icons.delete_outline,
            tooltip: l10n.courseRemove,
            isDestructive: true,
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

class _CourseRow extends StatelessWidget {
  const _CourseRow({
    super.key,
    required this.course,
    required this.color,
    required this.onTap,
  });

  final ClassCourse course;

  // null while it is not in the week
  final int? color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = this.color;
    final scheme = Theme.of(context).colorScheme;
    return NumerPressable(
      onTap: onTap,
      selected: color != null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: NumerSpace.md),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.code.replaceAll('/', '/\u200b'),
                    style: context.text.heading,
                  ),
                  Text(course.title, style: context.text.label),
                ],
              ),
            ),
            const SizedBox(width: NumerSpace.md),
            if (color == null)
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant)
            else
              Icon(Icons.check_rounded, color: ClassColor(context, color).full),
          ],
        ),
      ),
    );
  }
}
