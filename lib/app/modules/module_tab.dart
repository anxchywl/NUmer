import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/modules/module_camera.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/shared/widgets/tab_bar_clearance.dart';

import 'open_module.dart';

// a module left alone for this long starts again with fresh content
const _staleAfter = Duration(minutes: 10);

// a module that stands in the tab bar, it starts when its tab is first opened
class ModuleTab extends StatefulWidget {
  const ModuleTab({
    super.key,
    required this.module,
    this.eventToken,
    this.now = DateTime.now,
  });

  final ModuleDescriptor module;
  final String? eventToken;
  final DateTime Function() now;

  @override
  State<ModuleTab> createState() => _ModuleTabState();
}

class _ModuleTabState extends State<ModuleTab> {
  late final AppLifecycleListener _app;
  DateTime? _leftAt;
  bool _isSelected = true;
  int _start = 0;

  @override
  void initState() {
    super.initState();
    _app = AppLifecycleListener(
      onHide: () => _leftAt ??= widget.now(),
      onShow: () {
        if (_isSelected) setState(_comeBack);
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isSelected = TickerMode.of(context);
    if (isSelected == _isSelected) return;
    _isSelected = isSelected;
    isSelected ? _comeBack() : _leftAt = widget.now();
  }

  void _comeBack() {
    final leftAt = _leftAt;
    _leftAt = null;
    // a page or pop-up opened from here still needs what is under it
    if (leftAt == null || ModalRoute.isCurrentOf(context) == false) return;
    if (widget.now().difference(leftAt) >= _staleAfter) _start++;
  }

  @override
  void dispose() {
    _app.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        padding: media.padding.copyWith(bottom: tabBarClearance(context)),
      ),
      child: NumerTabScope(
        trailing: const ShellAvatarButton(),
        child: ModuleCamera(
          key: ValueKey(_start),
          id: widget.module.id,
          child: Builder(
            builder: (context) => buildModule(
              context,
              widget.module,
              eventToken: widget.eventToken,
            ),
          ),
        ),
      ),
    );
  }
}
