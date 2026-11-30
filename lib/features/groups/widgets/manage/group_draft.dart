import 'package:flutter/widgets.dart';

import '../../models/group.dart';

// what an admin typed and did not save yet, the form edits it and the header saves it
class GroupDraft extends ChangeNotifier {
  GroupDraft(this._group)
    : name = TextEditingController(text: _group.name),
      description = TextEditingController(text: _group.description),
      _visibility = _group.visibility,
      _rules = _group.rules {
    name.addListener(notifyListeners);
    description.addListener(notifyListeners);
  }

  final TextEditingController name;
  final TextEditingController description;
  Group _group;
  GroupVisibility _visibility;
  GroupRules _rules;
  bool _isSaving = false;
  bool _isDisposed = false;

  GroupVisibility get visibility => _visibility;

  set visibility(GroupVisibility value) {
    _visibility = value;
    notifyListeners();
  }

  GroupRules get rules => _rules;

  set rules(GroupRules value) {
    _rules = value;
    notifyListeners();
  }

  // the link members know has to go before they may not pass it on any more
  bool get closesInvite =>
      !_group.isPublic && _group.rules.membersInvite && !_rules.membersInvite;

  String get storedName => _group.name;

  String get storedDescription => _group.description;

  bool get isSaving => _isSaving;

  bool get isNameMissing => name.text.trim().isEmpty;

  bool get isChanged =>
      name.text.trim() != _group.name ||
      description.text.trim() != _group.description ||
      _visibility != _group.visibility ||
      _rules != _group.rules;

  // what somebody else saved shows up, unless it was edited here
  void follow(Group group) {
    final old = _group;
    _group = group;
    if (name.text.trim() == old.name && old.name != group.name) {
      name.text = group.name;
    }
    if (description.text.trim() == old.description &&
        old.description != group.description) {
      description.text = group.description;
    }
    if (_visibility == old.visibility) _visibility = group.visibility;
    if (_rules == old.rules) _rules = group.rules;
    notifyListeners();
  }

  Future<void> save(
    Future<void> Function(
      String name,
      String description,
      GroupVisibility visibility,
      GroupRules? rules,
    )
    write,
  ) async {
    _isSaving = true;
    notifyListeners();
    try {
      await write(
        name.text.trim(),
        description.text.trim(),
        _visibility,
        // only an owner may send them
        _rules == _group.rules ? null : _rules,
      );
    } finally {
      _isSaving = false;
      if (!_isDisposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    name.dispose();
    description.dispose();
    super.dispose();
  }
}
