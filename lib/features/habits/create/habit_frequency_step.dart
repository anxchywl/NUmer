import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/mode_switch.dart';

import '../models/habit.dart';
import '../widgets/habit_text.dart';
import 'habit_form.dart';
import 'habit_form_parts.dart';

const _cell = 44.0;
const _periods = [HabitPeriod.week, HabitPeriod.month, HabitPeriod.year];

class HabitFrequencyStep extends StatelessWidget {
  const HabitFrequencyStep({
    super.key,
    required this.form,
    required this.focus,
    required this.weekStart,
    required this.onAddDate,
  });

  final HabitForm form;
  final NumerSheetFocusMode focus;
  final WeekStart weekStart;
  final VoidCallback onAddDate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isTyping = focus.hidesChrome;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isTyping) ...[
          HabitChoices(
            children: [
              for (final (type, label) in [
                (HabitFrequencyType.daily, l10n.habitFrequencyEveryDay),
                (
                  HabitFrequencyType.specificDays,
                  l10n.habitFrequencySpecificTitle,
                ),
                (
                  HabitFrequencyType.repeatsInPeriod,
                  l10n.habitFrequencyTimesPerPeriodTitle,
                ),
                (HabitFrequencyType.interval, l10n.habitFrequencyWorkRestTitle),
              ])
                HabitChoice(
                  label: label,
                  isSelected: type == form.frequency,
                  onTap: () => form.change(() => form.frequency = type),
                ),
            ],
          ),
          HabitHint(_hint(l10n)),
        ],
        switch (form.frequency) {
          HabitFrequencyType.daily => const SizedBox.shrink(),
          HabitFrequencyType.specificDays => _specific(context, l10n),
          HabitFrequencyType.repeatsInPeriod => _perPeriod(context, l10n),
          HabitFrequencyType.interval => _cycle(context, l10n),
        },
      ],
    );
  }

  String _hint(AppLocalizations l10n) => switch (form.frequency) {
    HabitFrequencyType.daily => l10n.habitFrequencyDailyDescription,
    HabitFrequencyType.specificDays => l10n.habitFrequencySpecificDescription,
    HabitFrequencyType.repeatsInPeriod =>
      l10n.habitFrequencyTimesPerPeriodDescription,
    HabitFrequencyType.interval => l10n.habitFrequencyWorkRestDescription,
  };

  Widget _periodSwitch(AppLocalizations l10n) => ModeSwitch(
    labels: [
      l10n.habitFrequencyPeriodWeekLabel,
      l10n.habitFrequencyPeriodMonthLabel,
      l10n.habitFrequencyPeriodYearLabel,
    ],
    selected: _periods.indexOf(form.period),
    onSelect: (index) {
      HapticFeedback.selectionClick();
      form.setPeriod(_periods[index]);
    },
  );

  Widget _specific(BuildContext context, AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _periodSwitch(l10n),
      const SizedBox(height: NumerSpace.sm),
      switch (form.period) {
        HabitPeriod.week => _weekDays(context, l10n),
        HabitPeriod.month => _monthDays(context, l10n),
        HabitPeriod.year => _dates(context, l10n),
      },
    ],
  );

  Widget _weekDays(BuildContext context, AppLocalizations l10n) {
    final isMonday = weekStart == WeekStart.monday;
    return Row(
      children: [
        for (var index = 0; index < DateTime.daysPerWeek; index++)
          Expanded(
            child: _weekDay(context, l10n, isMonday ? index : index - 1),
          ),
      ],
    );
  }

  Widget _weekDay(BuildContext context, AppLocalizations l10n, int index) {
    // the fifth of january 2026 is a monday
    final day = DateTime(2026, 1, 5 + index);
    return _day(
      context,
      day.weekday,
      DateFormat.EEEEE(l10n.localeName).format(day),
      DateFormat.EEEE(l10n.localeName).format(day),
    );
  }

  Widget _monthDays(BuildContext context, AppLocalizations l10n) => Column(
    children: [
      for (var first = 1; first <= 31; first += 7)
        Row(
          children: [
            for (var day = first; day < first + 7; day++)
              Expanded(
                child: day > 31
                    ? const SizedBox.shrink()
                    : _day(context, day, '$day', l10n.habitDayOfMonth(day)),
              ),
          ],
        ),
    ],
  );

  Widget _day(BuildContext context, int day, String label, String said) {
    final scheme = Theme.of(context).colorScheme;
    final isOn = form.days.contains(day);
    return NumerPressable(
      semanticLabel: said,
      selected: isOn,
      onTap: () {
        HapticFeedback.selectionClick();
        form.toggle(form.days, day);
      },
      child: SizedBox(
        height: 48,
        child: Center(
          child: AnimatedContainer(
            duration: NumerMotion.of(context, NumerMotion.fast),
            width: _cell,
            height: _cell,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isOn ? scheme.primary : null,
            ),
            child: FittedBox(
              child: Text(
                label,
                style: context.text.itemStrong.copyWith(
                  color: isOn ? scheme.onPrimary : scheme.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dates(BuildContext context, AppLocalizations l10n) => HabitChoices(
    children: [
      for (final code in form.days.toList()..sort())
        Semantics(
          hint: l10n.habitRemoveDate(habitYearDate(l10n, code)),
          child: HabitChoice(
            label: habitYearDate(l10n, code),
            isSelected: true,
            onTap: () => form.toggle(form.days, code),
          ),
        ),
      HabitChoice(
        label: l10n.habitAddDateAction,
        isSelected: false,
        leading: const Icon(Icons.add_rounded, size: 18),
        onTap: onAddDate,
      ),
    ],
  );

  Widget _perPeriod(BuildContext context, AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!focus.hidesChrome) ...[
        _periodSwitch(l10n),
        const SizedBox(height: NumerSpace.md),
      ],
      Row(
        children: [
          SizedBox(
            width: 80,
            child: HabitField(
              key: const ValueKey('frequency_goal_input'),
              controller: form.goal,
              focusNode: focus.nodeFor('goal'),
              hint: '0',
              label: l10n.habitTimesPerPeriod,
              isNumber: true,
              maxDigits: 3,
              textAlign: TextAlign.center,
              onChanged: form.clampGoal,
            ),
          ),
          const SizedBox(width: NumerSpace.md),
          Expanded(
            child: Text(switch (form.period) {
              HabitPeriod.week => l10n.habitTimesPerWeek,
              HabitPeriod.month => l10n.habitTimesPerMonth,
              HabitPeriod.year => l10n.habitTimesPerYear,
            }, style: context.text.item),
          ),
        ],
      ),
    ],
  );

  Widget _cycle(BuildContext context, AppLocalizations l10n) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      if (!focus.hides('work')) ...[
        Flexible(child: Text(l10n.habitWorkLabel, style: context.text.item)),
        const SizedBox(width: NumerSpace.md),
        _cycleField(
          const ValueKey('work_days_input'),
          form.work,
          'work',
          l10n.habitWorkLabel,
          () => focus.moveTo('rest'),
        ),
      ],
      if (!focus.hidesChrome) const SizedBox(width: NumerSpace.md),
      if (!focus.hides('rest')) ...[
        _cycleField(
          const ValueKey('rest_days_input'),
          form.rest,
          'rest',
          l10n.habitRestLabel,
          null,
        ),
        const SizedBox(width: NumerSpace.md),
        Flexible(child: Text(l10n.habitRestLabel, style: context.text.item)),
      ],
    ],
  );

  Widget _cycleField(
    Key key,
    TextEditingController controller,
    String id,
    String label,
    VoidCallback? onNext,
  ) => SizedBox(
    width: 80,
    child: HabitField(
      key: key,
      controller: controller,
      focusNode: focus.nodeFor(id),
      hint: '0',
      label: label,
      isNumber: true,
      maxDigits: 3,
      textAlign: TextAlign.center,
      onChanged: form.clampCycle,
      onNext: onNext,
    ),
  );
}
