import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:numer_app/core/data/storage/class_plan_storage.dart';

import 'class_plan.dart';

abstract interface class ClassPlanStore implements Listenable {
  List<String> idsOf(String termId);

  String? selectedOf(String termId);

  Future<void> select(String termId, String id);

  List<ClassPick> picksOf(String id);

  Future<void> save(String id, List<ClassPick> picks);

  Future<String?> add(String termId, List<ClassPick> picks, {String name});

  // empty while it goes by its semester
  String nameOf(String id);

  Future<void> rename(String id, String name);

  Future<void> remove(String termId, String id);

  void dispose();
}

String termOfPlan(String id) => id.split('~').first;

// the saved picks of the open account, also when another device changes them
class StoredClassPlans extends ChangeNotifier implements ClassPlanStore {
  StoredClassPlans() : _uid = ClassPlanStorage.openUid {
    _changes = ClassPlanStorage.changes().listen((_) => notifyListeners());
    _preferences = _loadSelection();
  }

  final String? _uid;
  late final StreamSubscription<Object?> _changes;
  late final Future<SharedPreferences?> _preferences;
  final _selected = <String, String>{};
  bool _disposed = false;

  bool get _isOpen =>
      !_disposed && _uid != null && ClassPlanStorage.openUid == _uid;

  Future<SharedPreferences?> _loadSelection() async {
    final uid = _uid;
    if (uid == null) return null;
    final preferences = await SharedPreferences.getInstance();
    if (!_isOpen) return null;
    final selection = preferences.getStringList(
      ClassPlanStorage.choiceKey(uid),
    );
    if (selection != null) {
      _selected.addEntries(selection.map((id) => MapEntry(termOfPlan(id), id)));
      notifyListeners();
    }
    return preferences;
  }

  Map<int, String> _slotsOf(String termId) => {
    for (final id in ClassPlanStorage.ids)
      if (id == termId)
        1: id
      else if (id.startsWith('$termId~'))
        if (int.tryParse(id.substring(termId.length + 1)) case final slot?)
          if (slot >= 2) slot: id,
  };

  @override
  List<String> idsOf(String termId) {
    if (!_isOpen) return const [];
    final slots = _slotsOf(termId);
    return [
      for (final slot in slots.keys.toList()..sort())
        if (ClassPlanStorage.picksOf(slots[slot]!) != null) slots[slot]!,
    ];
  }

  @override
  String? selectedOf(String termId) => _isOpen ? _selected[termId] : null;

  @override
  Future<void> select(String termId, String id) async {
    final preferences = await _preferences;
    if (!_isOpen || preferences == null || !idsOf(termId).contains(id)) return;
    _selected[termId] = id;
    final written = preferences.setStringList(
      ClassPlanStorage.choiceKey(_uid!),
      _selected.values.toList(),
    );
    notifyListeners();
    await written;
  }

  @override
  List<ClassPick> picksOf(String id) =>
      _isOpen ? decodePicks(ClassPlanStorage.picksOf(id)) : const [];

  @override
  Future<void> save(String id, List<ClassPick> picks) async {
    if (!_isOpen) return;
    final exists = ClassPlanStorage.picksOf(id) != null;
    if (!exists &&
        (picks.isEmpty || id != termOfPlan(id) || idsOf(id).isNotEmpty)) {
      return;
    }
    await ClassPlanStorage.put(id, encodePlan(picks, nameOf(id)));
  }

  @override
  String nameOf(String id) =>
      _isOpen ? planNameIn(ClassPlanStorage.picksOf(id)) : '';

  @override
  Future<void> rename(String id, String name) async {
    if (!_isOpen || nameOf(id) == name) return;
    await ClassPlanStorage.put(id, encodePlan(picksOf(id), name));
  }

  @override
  Future<String?> add(
    String termId,
    List<ClassPick> picks, {
    String name = '',
  }) async {
    if (!_isOpen) return null;
    final slots = _slotsOf(termId).keys.toList()..sort();
    final id = idsOf(termId).isEmpty ? termId : '$termId~${slots.last + 1}';
    await ClassPlanStorage.put(id, encodePlan(picks, name));
    return _isOpen ? id : null;
  }

  @override
  Future<void> remove(String termId, String id) async {
    final ids = idsOf(termId);
    if (!ids.contains(id)) return;
    await ClassPlanStorage.put(id, null);
    final remaining = idsOf(termId).firstOrNull;
    if (selectedOf(termId) == id && remaining != null) {
      await select(termId, remaining);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_changes.cancel());
    super.dispose();
  }
}
