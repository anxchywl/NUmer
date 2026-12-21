part of 'local_database.dart';

extension LocalDatabaseClassPlans on LocalDatabase {
  // ends when the box closes
  Stream<Object?> classPlanChanges() =>
      _classPlansBox?.watch() ?? const Stream.empty();

  List<LocalClassPlan> dirtyClassPlans() =>
      (_classPlansBox?.values ?? const Iterable<LocalClassPlan>.empty())
          .where((plan) => plan.dirty)
          .toList(growable: false);

  LocalClassPlan? getClassPlanById(String id) => _classPlansBox?.get(id);

  Iterable<String> get classPlanIds =>
      _classPlansBox?.keys.whereType<String>() ?? const [];

  Future<void> putClassPlan(LocalClassPlan plan) async {
    await _classPlansBox?.put(plan.id, plan);
  }
}
