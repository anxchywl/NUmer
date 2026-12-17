import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:numer_app/core/data/storage/class_plan_storage.dart';

import 'class_plan.dart';

abstract interface class ClassPlanStore implements Listenable {
  List<ClassPick> picksOf(String termId);

  Future<void> save(String termId, List<ClassPick> picks);

  void dispose();
}

// the saved picks of the open account, also when another device changes them
class StoredClassPlans extends ChangeNotifier implements ClassPlanStore {
  StoredClassPlans() : _uid = ClassPlanStorage.openUid {
    _changes = ClassPlanStorage.changes().listen((_) => notifyListeners());
  }

  final String? _uid;
  late final StreamSubscription<Object?> _changes;

  bool get _isOpen => _uid != null && ClassPlanStorage.openUid == _uid;

  @override
  List<ClassPick> picksOf(String termId) =>
      _isOpen ? decodePicks(ClassPlanStorage.picksOf(termId)) : const [];

  @override
  Future<void> save(String termId, List<ClassPick> picks) async {
    if (!_isOpen) return;
    await ClassPlanStorage.put(termId, encodePicks(picks));
  }

  @override
  void dispose() {
    unawaited(_changes.cancel());
    super.dispose();
  }
}
