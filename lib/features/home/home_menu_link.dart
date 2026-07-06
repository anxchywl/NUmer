import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'grid/home_grid_controller.dart';
import 'home_dim.dart';

// lets the shell dim its bar with home while the menu of a tile is open
class HomeMenuLink extends ChangeNotifier {
  HomeGridController? _grid;

  void attach(HomeGridController grid) {
    _grid = grid;
    notifyListeners();
  }

  // home leaves while the tree is locked, so nobody is told
  void detach() => _grid = null;
}

class HomeMenuBarDim extends StatelessWidget {
  const HomeMenuBarDim({super.key, required this.link, required this.child});

  final HomeMenuLink link;
  final Widget child;

  @override
  Widget build(BuildContext context) => HomeDimArea(
    child: Stack(
      children: [
        child,
        Positioned.fill(
          child: Padding(
            padding: NumerTabBar.marginOf(context),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(NumerTabBar.height / 2),
              child: ListenableBuilder(
                listenable: link,
                builder: (context, _) => switch (link._grid) {
                  final grid? => HomeDim(controller: grid),
                  null => const SizedBox.shrink(),
                },
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
