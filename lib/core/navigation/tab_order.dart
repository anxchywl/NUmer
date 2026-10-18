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

  // a module only becomes a tab when it is chosen
  static const modulePrefix = 'module:';

  final SharedPreferences _prefs;

  List<String> get _order => _prefs.getStringList(_orderKey) ?? const [];
  Set<String> get _hidden => {...?_prefs.getStringList(_hiddenKey)};

  // a tab the choice does not know yet comes last
  List<String> arranged(List<String> available) {
    final known = _order.where(available.contains).toList();
    return [...known, ...available.where((id) => !known.contains(id))];
  }

  List<String> shown(List<String> available) {
    final (all, known, hidden) = (arranged(available), {..._order}, _hidden);
    bool isChosen(String id) =>
        !hidden.contains(id) &&
        (known.contains(id) || !id.startsWith(modulePrefix));
    final chosen = all.where(isChosen).take(max).toList();
    // a chosen tab can disappear, a hidden one takes its place then
    final spare = all.where((id) => !chosen.contains(id));
    return [...chosen, ...spare.take((min - chosen.length).clamp(0, min))];
  }

  Future<void> set(List<String> shown, List<String> hidden) {
    if (shown.length < min || shown.length > max) return Future.value();
    return _save([...shown, ...hidden], shown.toSet());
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
