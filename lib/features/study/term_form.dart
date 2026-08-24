import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/word_choice.dart';

const _firstYear = 2010;

// far enough to plan a whole degree
const _yearsAhead = 6;

// a new semester is a season and a year, opened at the one after the newest
class TermForm extends StatefulWidget {
  const TermForm({
    super.key,
    required this.newest,
    required this.onAdd,
    required this.onBack,
  });

  final Term? newest;
  final ValueChanged<Term> onAdd;

  // null when there is nothing to go back to
  final VoidCallback? onBack;

  @override
  State<TermForm> createState() => _TermFormState();
}

class _TermFormState extends State<TermForm> {
  final int _thisYear = DateTime.now().year;
  late Term _term = widget.newest?.next ?? Term.on(DateTime.now());

  String _season(AppLocalizations l10n, Season season) => switch (season) {
    Season.spring => l10n.seasonSpring,
    Season.summer => l10n.seasonSummer,
    Season.fall => l10n.seasonFall,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onBack = widget.onBack;
    return Padding(
      padding: const EdgeInsets.all(NumerSpace.sm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: NumerSpace.sm,
            children: [
              for (final season in Season.values)
                WordChoice(
                  label: _season(l10n, season),
                  isSelected: season == _term.season,
                  onTap: () => setState(() => _term = Term(_term.year, season)),
                ),
            ],
          ),
          const SizedBox(height: NumerSpace.sm),
          _year(context, l10n),
          const SizedBox(height: NumerSpace.sm),
          Row(
            children: [
              SizedBox(
                width: 48,
                child: onBack == null
                    ? null
                    : NumerIconAction(
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).backButtonTooltip,
                        onPressed: onBack,
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
              ),
              Expanded(
                child: Center(
                  child: FilledButton(
                    onPressed: () => widget.onAdd(_term),
                    child: Text(l10n.add),
                  ),
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
        ],
      ),
    );
  }

  Widget _year(BuildContext context, AppLocalizations l10n) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: NumerSpace.sm,
    children: [
      _step(l10n.previousYear, Icons.chevron_left_rounded, -1),
      Semantics(
        liveRegion: true,
        child: Text('${_term.year}', style: context.text.heading),
      ),
      _step(l10n.nextYear, Icons.chevron_right_rounded, 1),
    ],
  );

  Widget _step(String tooltip, IconData icon, int by) {
    final year = _term.year + by;
    final isOpen = year >= _firstYear && year <= _thisYear + _yearsAhead;
    return NumerIconAction(
      tooltip: tooltip,
      icon: Icon(icon),
      onPressed: isOpen
          ? () => setState(() => _term = Term(_term.year + by, _term.season))
          : null,
    );
  }
}
