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
import 'package:numer_app/shared/widgets/sheet_bar.dart';
import 'package:numer_app/shared/widgets/step_button.dart';
import 'package:numer_app/shared/widgets/swipe_row.dart';
import 'package:numer_app/shared/widgets/word_choice.dart';

import '../data/export_service.dart';

final _firstMonth = DateTime(2025);

// the sessions of one month as a calendar file, handed on once it is written
class ExportForm extends StatefulWidget {
  const ExportForm({super.key, required this.onBack});

  final VoidCallback onBack;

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
  int _wait = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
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

  void _start() {
    final wait = ExportService.remainingCooldownSeconds;
    if (wait == 0) {
      unawaited(_export());
      return;
    }
    setState(() => _wait = wait);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _wait--);
      if (_wait > 0) return;
      timer.cancel();
      unawaited(_export());
    });
  }

  void _stop() {
    _timer?.cancel();
    setState(() => _wait = 0);
  }

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context)!;
    final names = {
      for (final course in context.read<AppState>().courses)
        course.id: course.name,
    };
    final id = _courseId;
    ExportService.markExportStarted();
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
      if (!mounted) return;
      setState(() => _file = file);
      await _share();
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

  Future<void> _share() =>
      SharePlus.instance.share(ShareParams(files: [XFile(_file!)]));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final count = _count;
    final isBusy = _isWriting || _wait > 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetBar(title: l10n.exportToCalendar, onBack: widget.onBack),
        const SizedBox(height: NumerSpace.md),
        IgnorePointer(ignoring: isBusy, child: _courses(l10n)),
        const SizedBox(height: NumerSpace.md),
        _months(l10n, isBusy: isBusy),
        Text(
          _wait > 0
              ? l10n.exportWillStartIn(_wait)
              : count == null
              ? ''
              : l10n.sessionsFound(count),
          textAlign: TextAlign.center,
          style: context.text.label,
        ),
        const SizedBox(height: NumerSpace.lg),
        FilledButton(
          onPressed: _wait > 0
              ? _stop
              : _isWriting || (count ?? 0) == 0
              ? null
              : _file == null
              ? _start
              : _share,
          child: NumerButtonChild(
            label: _wait > 0
                ? l10n.cancel
                : _file == null
                ? l10n.export
                : l10n.shareFile,
            loading: _isWriting,
            loadingHint: l10n.loadingHint,
          ),
        ),
      ],
    );
  }

  Widget _courses(AppLocalizations l10n) {
    final courses = context.watch<AppState>().courses;
    return SwipeRow(
      selected: courses.indexWhere((course) => course.id == _courseId) + 1,
      children: [
        WordChoice(
          label: l10n.allCourses,
          isSelected: _courseId == null,
          onTap: () => _change(() => _courseId = null),
        ),
        for (final course in courses)
          WordChoice(
            label: course.name,
            color: course.color,
            isSelected: course.id == _courseId,
            onTap: () => _change(() => _courseId = course.id),
          ),
      ],
    );
  }

  Widget _months(AppLocalizations l10n, {required bool isBusy}) => Row(
    children: [
      StepButton(
        icon: Icons.chevron_left_rounded,
        label: l10n.previousMonth,
        onTap: isBusy || !_month.isAfter(_firstMonth) ? null : () => _turn(-1),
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
        onTap: isBusy || !_month.isBefore(_lastMonth) ? null : () => _turn(1),
      ),
    ],
  );
}
