import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/storage.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';
import 'package:numer_app/shared/widgets/step_button.dart';

import '../data/export_service.dart';

final _firstMonth = DateTime(2025);

// the sessions of one month as a calendar file, handed on once it is written
class ExportForm extends StatefulWidget {
  const ExportForm({super.key});

  @override
  State<ExportForm> createState() => _ExportFormState();
}

class _ExportFormState extends State<ExportForm> {
  late DateTime _month = _within(Storage.getLastExportMonth() ?? _lastMonth);
  final DateTime _lastMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  );

  // null for all of them
  String? _courseId;
  List<Map<String, dynamic>>? _sessions;

  // written for what is chosen now
  String? _file;
  bool _isWriting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final sessions = await Storage.getSessions();
    if (mounted) setState(() => _sessions = sessions);
  }

  DateTime _within(DateTime month) => month.isBefore(_firstMonth)
      ? _firstMonth
      : month.isAfter(_lastMonth)
      ? _lastMonth
      : month;

  DateTime get _nextMonth => DateTime(_month.year, _month.month + 1);

  int? get _count => _sessions?.where((session) {
    final start = session['startUtc'] as DateTime;
    return (_courseId == null || session['courseId'] == _courseId) &&
        !start.isBefore(_month) &&
        start.isBefore(_nextMonth) &&
        (session['seconds'] as int) > 0;
  }).length;

  void _change(VoidCallback change) => setState(() {
    change();
    _file = null;
  });

  void _turn(int by) {
    _change(() => _month = DateTime(_month.year, _month.month + by));
    Storage.setLastExportMonth(_month);
  }

  Future<void> _export(BuildContext button) async {
    final l10n = AppLocalizations.of(context)!;
    final names = {
      for (final course in context.read<AppState>().courses)
        course.id: course.name,
    };
    final id = _courseId;
    setState(() => _isWriting = true);
    try {
      final file = await ExportService.exportSessionsToCalendar(
        courseId: id,
        exportTitle: id == null
            ? l10n.allCourses
            : names[id] ?? l10n.courseFallback,
        sinceDate: _month,
        untilDate: _nextMonth,
        courseNames: names,
        studiedLabel: l10n.studiedLabel,
      );
      if (!mounted || !button.mounted) return;
      setState(() => _file = file);
      await _share(button);
    } on Exception catch (error) {
      if (!mounted) return;
      showAppMessage(
        context,
        l10n.exportFailedMessage('$error'.replaceAll('Exception: ', '')),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isWriting = false);
    }
  }

  Future<void> _share(BuildContext button) {
    final box = button.findRenderObject()! as RenderBox;
    return SharePlus.instance.share(
      ShareParams(
        files: [XFile(_file!)],
        // an ipad points the share menu at the button
        sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final count = _count;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NumerSheetBar(title: l10n.exportToCalendar, hasBack: false),
        const SizedBox(height: NumerSpace.md),
        IgnorePointer(ignoring: _isWriting, child: _courses(l10n)),
        const SizedBox(height: NumerSpace.md),
        _months(l10n),
        Text(
          count == null ? '' : l10n.sessionsFound(count),
          textAlign: TextAlign.center,
          style: context.text.label,
        ),
        const SizedBox(height: NumerSpace.lg),
        Builder(
          builder: (button) => FilledButton(
            onPressed: _isWriting || (count ?? 0) == 0
                ? null
                : () => unawaited(
                    _file == null ? _export(button) : _share(button),
                  ),
            child: NumerButtonChild(
              label: _file == null ? l10n.export : l10n.shareFile,
              loading: _isWriting,
              loadingHint: l10n.loadingHint,
            ),
          ),
        ),
      ],
    );
  }

  Widget _courses(AppLocalizations l10n) {
    final courses = context.watch<AppState>().courses;
    return NumerSwipeRow(
      selected: courses.indexWhere((course) => course.id == _courseId) + 1,
      children: [
        NumerWordChoice(
          label: l10n.allCourses,
          isSelected: _courseId == null,
          onTap: () => _change(() => _courseId = null),
        ),
        for (final course in courses)
          NumerWordChoice(
            label: course.name,
            color: course.color,
            isSelected: course.id == _courseId,
            onTap: () => _change(() => _courseId = course.id),
          ),
      ],
    );
  }

  Widget _months(AppLocalizations l10n) => Row(
    children: [
      StepButton(
        icon: Icons.chevron_left_rounded,
        label: l10n.previousMonth,
        onTap: _isWriting || !_month.isAfter(_firstMonth)
            ? null
            : () => _turn(-1),
      ),
      Expanded(
        child: Text(
          DateFormat.yMMMM(l10n.localeName).format(_month),
          textAlign: TextAlign.center,
          style: context.text.heading,
        ),
      ),
      StepButton(
        icon: Icons.chevron_right_rounded,
        label: l10n.nextMonth,
        onTap: _isWriting || !_month.isBefore(_lastMonth)
            ? null
            : () => _turn(1),
      ),
    ],
  );
}
