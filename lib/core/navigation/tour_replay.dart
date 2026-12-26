import 'package:flutter/foundation.dart';

// the settings ask for the tour, the shell plays it
class TourReplay extends ChangeNotifier {
  static final instance = TourReplay();

  void ask() => notifyListeners();
}
