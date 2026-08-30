import 'dart:io';

import 'package:flutter/services.dart';
import 'package:gradus_feature/gradus_feature.dart';

import 'package:numer_app/core/identity/module_session.dart';

import 'course_work.dart';

typedef SyllabusImporterFactory =
    SyllabusImporter Function({
      required Uri baseUri,
      required GradusIdToken idToken,
      required Future<bool> Function() onSessionExpired,
    });

// turns a file the student picks into assignments, nothing here is saved
class SyllabusReader {
  SyllabusReader({
    required Uri? Function() address,
    required ModuleSession session,
    SyllabusImporterFactory create = createSyllabusImporter,
  }) : _address = address,
       _session = session,
       _create = create;

  final Uri? Function() _address;
  final ModuleSession _session;
  final SyllabusImporterFactory _create;

  SyllabusImporter? _importer;
  (Uri, String)? _madeFor;

  // it cannot read anything without its server
  bool get isAvailable => _address() != null;

  // null when no file was picked or another account is open by now
  Future<List<WorkItem>?> read(String uid) async {
    final address = _address();
    if (address == null) {
      throw const SyllabusImportFailure(SyllabusImportProblem.unavailable);
    }
    final draft = await _pickAndRead(_importerFor(address, uid));
    if (draft == null || !_session.isCurrent(uid)) return null;
    if (draft.assessments.isEmpty) {
      throw const SyllabusImportFailure(SyllabusImportProblem.nothingFound);
    }
    return [
      for (final found in draft.assessments)
        WorkItem.fresh(name: found.name, weight: found.weight),
    ];
  }

  Future<SyllabusDraft?> _pickAndRead(SyllabusImporter importer) async {
    try {
      return await importer.importFromFile();
    } on IOException {
      throw const SyllabusImportFailure(SyllabusImportProblem.network);
    } on PlatformException {
      throw const SyllabusImportFailure(SyllabusImportProblem.unavailable);
    }
  }

  SyllabusImporter _importerFor(Uri address, String uid) {
    final current = _importer;
    if (current != null && _madeFor == (address, uid)) return current;
    _madeFor = (address, uid);
    return _importer = _create(
      baseUri: address,
      idToken: _session.idTokenFor(uid),
      onSessionExpired: () => _session.renewFor(uid),
    );
  }
}
