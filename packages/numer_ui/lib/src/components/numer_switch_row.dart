import 'package:flutter/material.dart';

import '../feedback/numer_feedback.dart';
import '../tokens/numer_space.dart';
import '../tokens/numer_text.dart';
import '../tokens/numer_tile_text.dart';

const numerSwitchRowHeight = 56.0;

class NumerSwitchRow extends StatelessWidget {
  const NumerSwitchRow({
    super.key,
    required this.title,
    required this.isOn,
    required this.onChanged,
  });

  final String title;
  final bool isOn;
  final ValueChanged<bool> onChanged;

  void _set(bool isOn) {
    NumerFeedback.play(isOn ? NumerTouch.on : NumerTouch.off);
    onChanged(isOn);
  }

  // the whole row flips it, the switch alone is a small target
  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _set(!isOn),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: numerSwitchRowHeight),
        child: Row(
          spacing: NumerSpace.md,
          children: [
            Expanded(child: Text(title, style: context.text.itemStrong)),
            Switch(value: isOn, onChanged: _set),
          ],
        ),
      ),
    ),
  );
}
