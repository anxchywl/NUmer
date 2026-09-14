import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

const _height = 56.0;

class SettingsSwitchRow extends StatelessWidget {
  const SettingsSwitchRow({
    super.key,
    required this.title,
    required this.isOn,
    required this.onChanged,
  });

  final String title;
  final bool isOn;

  // null while it has to stay as it is
  final ValueChanged<bool>? onChanged;

  void _set(bool isOn) {
    HapticFeedback.selectionClick();
    onChanged?.call(isOn);
  }

  // the whole row flips it, the switch alone is a small target
  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onChanged == null ? null : () => _set(!isOn),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _height),
        child: Row(
          spacing: NumerSpace.md,
          children: [
            Expanded(child: Text(title, style: context.text.itemStrong)),
            Switch(value: isOn, onChanged: onChanged == null ? null : _set),
          ],
        ),
      ),
    ),
  );
}
