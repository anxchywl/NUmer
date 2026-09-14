import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _orderKey = 'tab_order_v1';
const _hiddenKey = 'tab_hidden_v1';

// a tab as the settings show it
class TabChoice {
  const TabChoice({
    required this.id,
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String id;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

// the tabs this account can have, the app knows them and the settings do not
class TabCatalog {
  const TabCatalog(this.of);

  final List<TabChoice> Function(BuildContext context) of;
}

// which tabs stand in the bar and in what order, one choice for the device like the theme
class TabOrder extends ChangeNotifier {
  TabOrder(this._prefs);

  static const min = 3;
  static const max = 5;

  final SharedPreferences _prefs;

  List<String> get _order => _prefs.getStringList(_orderKey) ?? const [];
  Set<String> get _hidden => {...?_prefs.getStringList(_hiddenKey)};

  // a tab the choice does not know yet comes last
  List<String> arranged(List<String> available) {
    final known = _order.where(available.contains).toList();
    return [...known, ...available.where((id) => !known.contains(id))];
  }

  List<String> shown(List<String> available) {
    final (all, hidden) = (arranged(available), _hidden);
    final chosen = all.where((id) => !hidden.contains(id)).take(max).toList();
    // a chosen tab can disappear, a hidden one takes its place then
    final spare = all.where((id) => !chosen.contains(id));
    return [...chosen, ...spare.take((min - chosen.length).clamp(0, min))];
  }

  bool canChange(String id, List<String> available) {
    final now = shown(available);
    return now.contains(id) ? now.length > min : now.length < max;
  }

  Future<void> setShown(String id, List<String> available, bool isShown) {
    final now = shown(available).toSet();
    if (now.contains(id) == isShown || !canChange(id, available)) {
      return Future.value();
    }
    isShown ? now.add(id) : now.remove(id);
    return _save(arranged(available), now);
  }

  Future<void> move(int from, int to, List<String> available) {
    final now = shown(available).toSet();
    final ids = arranged(available);
    ids.insert(to, ids.removeAt(from));
    return _save(ids, now);
  }

  Future<void> _save(List<String> ids, Set<String> shown) async {
    final next = [...ids];
    // a tab that is away for now keeps its place
    final order = [
      for (final id in _order) ids.contains(id) ? next.removeAt(0) : id,
      ...next,
    ];
    final hidden = {
      ..._hidden.where((id) => !ids.contains(id)),
      ...ids.where((id) => !shown.contains(id)),
    };
    // what is remembered is there at once, the writes may finish later
    final written = [
      _prefs.setStringList(_orderKey, order),
      _prefs.setStringList(_hiddenKey, [...hidden]),
    ];
    notifyListeners();
    await Future.wait(written);
  }
}
