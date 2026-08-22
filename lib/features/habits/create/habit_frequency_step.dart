import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/mode_switch.dart';
import 'package:numer_app/shared/widgets/word_choice.dart';

import '../models/habit.dart';
import '../widgets/habit_text.dart';
import 'habit_form.dart';
import 'habit_form_parts.dart';
import 'habit_period_turner.dart';

const _cell = 44.0;

// a cycle of work and rest is still kept, but no longer made
const _frequencies = [
  HabitFrequencyType.daily,
  HabitFrequencyType.specificDays,
  HabitFrequencyType.repeatsInPeriod,
];

class HabitFrequencyStep extends StatelessWidget {
  const HabitFrequencyStep({
    super.key,
    required this.form,
    required this.weekStart,
    required this.onAddDate,
  });

  final HabitForm form;
  final WeekStart weekStart;
  final VoidCallback onAddDate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ModeSwitch(
          labels: [
            l10n.habitFrequencyEveryDay,
            l10n.habitFrequencySpecificTitle,
            l10n.habitFrequencyTimesPerPeriodTitle,
          ],
          selected: _frequencies.indexOf(form.frequency),
          onSelect: (index) {
            HapticFeedback.selectionClick();
            form.change(() => form.frequency = _frequencies[index]);
          },
        ),
        HabitHint(_hint(l10n), textAlign: TextAlign.center),
        switch (form.frequency) {
          HabitFrequencyType.specificDays => _specific(context, l10n),
          HabitFrequencyType.repeatsInPeriod => _perPeriod(context, l10n),
          _ => const SizedBox.shrink(),
        },
      ],
    );
  }

  String _hint(AppLocalizations l10n) => switch (form.frequency) {
    HabitFrequencyType.specificDays => l10n.habitFrequencySpecificDescription,
    HabitFrequencyType.repeatsInPeriod =>
      l10n.habitFrequencyTimesPerPeriodDescription,
    // made before, shown until another is chosen
    HabitFrequencyType.interval => habitRule(l10n, form.edited()),
    _ => l10n.habitFrequencyDailyDescription,
  };

  Widget _specific(BuildContext context, AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      HabitPeriodTurner(
        form: form,
        labels: [
          l10n.habitFrequencyPeriodWeekLabel,
          l10n.habitFrequencyPeriodMonthLabel,
          l10n.habitFrequencyPeriodYearLabel,
        ],
      ),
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
          child: WordChoice(
            label: habitYearDate(l10n, code),
            isSelected: true,
            onTap: () => form.toggle(form.days, code),
          ),
        ),
      WordChoice(
        label: l10n.habitAddDateAction,
        isSelected: false,
        leading: const Icon(Icons.add_rounded, size: 18),
        onTap: onAddDate,
      ),
    ],
  );

  Widget _perPeriod(BuildContext context, AppLocalizations l10n) {
    final unit = switch (form.period) {
      HabitPeriod.week => l10n.habitTimesPerWeek,
      HabitPeriod.month => l10n.habitTimesPerMonth,
      HabitPeriod.year => l10n.habitTimesPerYear,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: NumerSpace.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _step(context, Icons.remove_rounded, l10n.habitFewerUnit(unit), -1),
            SizedBox(
              width: MediaQuery.textScalerOf(context).scale(96),
              child: Text(
                '${form.goal}',
                textAlign: TextAlign.center,
                style: context.text.figureLarge,
              ),
            ),
            _step(context, Icons.add_rounded, l10n.habitMoreUnit(unit), 1),
          ],
        ),
        HabitPeriodTurner(
          form: form,
          labels: [l10n.habitAWeek, l10n.habitAMonth, l10n.habitAYear],
        ),
      ],
    );
  }

  // held, it runs on by itself
  Widget _step(BuildContext context, IconData icon, String label, int by) {
    final next = form.goal + by;
    final canStep = next >= 1 && next <= form.maxGoal;
    return HabitHoldButton(
      label: label,
      onStep: canStep ? () => form.stepGoal(by) : null,
      child: SizedBox.square(
        dimension: 56,
        child: Icon(
          icon,
          size: 28,
          color: Theme.of(
            context,
          ).colorScheme.primary.withValues(alpha: canStep ? 1 : 0.38),
        ),
      ),
    );
  }
}
