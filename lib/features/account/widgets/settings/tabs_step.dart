import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/core/navigation/tab_order.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'settings_step.dart';
import 'settings_switch_row.dart';

const _heldScale = 1.03;

// the bar as it will look, and under it every tab to switch and to drag
class TabsStep extends StatelessWidget {
  const TabsStep({super.key});

  @override
  Widget build(BuildContext context) {
    final order = context.watch<TabOrder>();
    final tabs = {
      for (final tab in context.read<TabCatalog>().of(context)) tab.id: tab,
    };
    final available = tabs.keys.toList();
    final shown = order.shown(available);
    final ids = order.arranged(available);
    return SettingsStepBody(
      title: AppLocalizations.of(context)!.tabsTitle,
      children: [
        _Preview(tabs: [for (final id in shown) tabs[id]!]),
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          proxyDecorator: _held,
          onReorderStart: (_) => HapticFeedback.mediumImpact(),
          onReorder: (from, to) =>
              order.move(from, to > from ? to - 1 : to, available),
          itemCount: ids.length,
          itemBuilder: (context, index) {
            final id = ids[index];
            return _TabRow(
              key: ValueKey(id),
              index: index,
              title: tabs[id]!.label,
              isOn: shown.contains(id),
              onChanged: order.canChange(id, available)
                  ? (isOn) => order.setShown(id, available, isOn)
                  : null,
            );
          },
        ),
      ],
    );
  }

  // the held row grows a little, the others make room
  Widget _held(Widget child, int _, Animation<double> lift) => ScaleTransition(
    scale: lift.drive(Tween(begin: 1, end: _heldScale)),
    child: Material(type: MaterialType.transparency, child: child),
  );
}

class _Preview extends StatelessWidget {
  const _Preview({required this.tabs});

  final List<TabChoice> tabs;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: AnimatedSwitcher(
        duration: NumerMotion.of(context, NumerMotion.base),
        child: MediaQuery.removeViewPadding(
          key: ValueKey(tabs.map((tab) => tab.id).join(' ')),
          context: context,
          removeLeft: true,
          removeRight: true,
          removeBottom: true,
          child: NumerTabBar(
            // no tab is open in a picture of the bar
            currentIndex: -1,
            onTap: (_) {},
            items: [
              for (final tab in tabs)
                NumerTabItem(
                  label: tab.label,
                  icon: tab.icon,
                  selectedIcon: tab.selectedIcon,
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _TabRow extends StatelessWidget {
  const _TabRow({
    super.key,
    required this.index,
    required this.title,
    required this.isOn,
    required this.onChanged,
  });

  final int index;
  final String title;
  final bool isOn;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => ReorderableDelayedDragStartListener(
    index: index,
    child: Row(
      children: [
        Expanded(
          child: SettingsSwitchRow(
            title: title,
            isOn: isOn,
            onChanged: onChanged,
          ),
        ),
        ReorderableDragStartListener(
          index: index,
          child: SizedBox.square(
            dimension: 48,
            child: Align(
              alignment: Alignment.centerRight,
              child: Icon(
                Icons.drag_handle_rounded,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
